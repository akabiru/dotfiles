-- vim-test with vimux strategy: runs tests in a tmux pane
-- See: https://github.com/vim-test/vim-test
return {
  "vim-test/vim-test",
  dependencies = {
    "preservim/vimux",
  },
  config = function()
    vim.cmd("let test#strategy = 'vimux'")

    -- Dockerized OpenProject-style repos can't run rspec on the host; tests
    -- run inside the container via `bin/compose rspec`. Detect that layout
    -- (a `bin/compose` script alongside a `docker-compose.yml`) and point the
    -- rspec runner at it. Any other Ruby project keeps the default binstub.
    local function set_ruby_runner()
      local file = vim.api.nvim_buf_get_name(0)
      local from = file ~= "" and vim.fs.dirname(file) or vim.fn.getcwd()
      local compose = vim.fs.find("docker-compose.yml", { upward = true, path = from })[1]
      local root = compose and vim.fs.dirname(compose)
      if root and vim.fn.filereadable(root .. "/bin/compose") == 1 then
        vim.g["test#ruby#rspec#executable"] = "bin/compose rspec"
      else
        vim.g["test#ruby#rspec#executable"] = nil -- fall back to vim-test's default
      end
    end

    vim.api.nvim_create_autocmd("FileType", {
      pattern = "ruby",
      callback = set_ruby_runner,
      desc = "Use `bin/compose rspec` inside dockerized OpenProject repos",
    })

    -- OpenProject's frontend Vitest specs only resolve through the Angular
    -- esbuild builder (`ng test`): it wires up the `core-*` tsconfig path
    -- aliases and the test setup. vim-test would shell out to bare vitest and
    -- fail. So run the spec through the builder, the same way `set_ruby_runner`
    -- routes rspec. jsdom can't be forced from the CLI (the builder schema
    -- requires >=1 browser), so pin a single headless chromium.

    -- Gate strictly to OpenProject: its frontend package names itself, so this
    -- never fires in another Angular repo that happens to share the layout.
    -- The marker is intrinsic to the checkout, so it also holds in worktrees
    -- and any clone location.
    local function op_frontend(repo)
      local pkg = repo .. "/frontend/package.json"
      return vim.fn.filereadable(pkg) == 1
        and table.concat(vim.fn.readfile(pkg), "\n"):find('"openproject-frontend"', 1, true) ~= nil
    end

    -- A module's specs live outside `frontend/`; the builder only sees them
    -- through the symlink that links the module into the plugins directory.
    local function linked_plugin_path(repo, module, rest)
      local linked = "src/app/features/plugins/linked"
      local suffix = "/modules/" .. module .. "/frontend/module"
      for name, kind in vim.fs.dir(repo .. "/frontend/" .. linked) do
        local target = kind == "link" and vim.uv.fs_readlink(repo .. "/frontend/" .. linked .. "/" .. name)
        if target and target:gsub("/+$", ""):sub(-#suffix) == suffix then
          return linked .. "/" .. name .. "/" .. rest
        end
      end
    end

    -- Returns (repo_root, path_relative_to_frontend) for an OpenProject
    -- frontend spec, or nil to let vim-test handle the file normally.
    local function op_frontend_spec()
      local file = vim.api.nvim_buf_get_name(0)
      if not file:match("%.spec%.ts$") then
        return nil
      end

      local repo, rel = file:match("^(.*)/frontend/(src/.+)$")
      if repo and op_frontend(repo) then
        return repo, rel
      end

      local module, rest
      repo, module, rest = file:match("^(.*)/modules/([^/]+)/frontend/module/(.+)$")
      if repo and op_frontend(repo) then
        rel = linked_plugin_path(repo, module, rest)
        if rel then
          return repo, rel
        end
      end
      return nil
    end

    -- Vitest names a test by its enclosing suites and its own title joined
    -- with " > ", and the builder matches `--filter` against that as a regex.
    local function nearest_test_filter()
      vim.cmd("runtime autoload/test/javascript.vim")
      local position = { file = vim.fn.expand("%"), line = vim.fn.line("."), col = vim.fn.col(".") }
      local name = vim.fn["test#base#nearest_test"](position, vim.g["test#javascript#patterns"])
      local parts = vim.list_extend(name.namespace, name.test)
      if #parts == 0 then
        return nil
      end
      return vim.fn["test#base#escape_regex"](table.concat(parts, " > "))
    end

    -- Returns a function that runs the current OpenProject frontend spec
    -- (only the test under the cursor when `nearest`), or falls back to the
    -- given vim-test command for every other file.
    local function run_frontend_spec_or(fallback, nearest)
      return function()
        local repo, rel = op_frontend_spec()
        if not repo then
          vim.cmd(fallback)
          return
        end

        -- The spec path and test name come from the opened buffer, so they are
        -- attacker-controlled in a cloned repo. Each is passed through
        -- vim.fn.shellescape() before it reaches the shell to prevent command
        -- injection.
        local args = { "--include=" .. vim.fn.shellescape(rel) }
        local filter = nearest and nearest_test_filter()
        if filter then
          table.insert(args, "--filter=" .. vim.fn.shellescape(filter))
        end
        vim.list_extend(args, { "--browsers=chromium", "--headless" })

        -- `config/database.yml` is the local-setup marker (the docker setup
        -- forbids it, which is how bin/compose itself tells the two apart). Local:
        -- run on the host. Docker: exec into the running `frontend` container.
        local runner
        if vim.fn.filereadable(repo .. "/config/database.yml") == 1 then
          runner = string.format("cd %s/frontend && npm test --", vim.fn.shellescape(repo))
        else
          -- bin/compose resolves a relative compose file, so it must run from the
          -- repo root; the container WORKDIR is already `frontend/`. The inner
          -- login shell receives the arguments as positional parameters, so they
          -- need escaping for the tmux pane shell only.
          runner = string.format(
            [[cd %s && bin/compose exec frontend bash -lc 'npm test -- "$@"' --]],
            vim.fn.shellescape(repo)
          )
        end

        -- Going through vim-test's shell entry point records the command, so
        -- TestLast repeats it.
        vim.fn["test#shell"](runner .. " " .. table.concat(args, " "), "vimux")
      end
    end

    vim.keymap.set("n", "<leader>tn", run_frontend_spec_or("TestNearest", true), { desc = "Run nearest test" })
    vim.keymap.set("n", "<leader>tf", run_frontend_spec_or("TestFile", false), { desc = "Run test file" })
    vim.keymap.set("n", "<leader>ts", ":TestSuite<CR>", { desc = "Run test suite" })
    vim.keymap.set("n", "<leader>tl", ":TestLast<CR>", { desc = "Run last test" })
    vim.keymap.set("n", "<leader>tv", ":TestVisit<CR>", { desc = "Visit test file" })
  end,
}
