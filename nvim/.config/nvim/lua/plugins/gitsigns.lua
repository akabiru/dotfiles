-- Enable inline current-line git blame (GitLens-style virtual text at EOL)
-- See: https://github.com/lewis6991/gitsigns.nvim
-- Commit that last touched the line under the cursor, or nil (after notifying why).
local function blame_sha()
  local file = vim.fn.expand("%:p")
  if file == "" then
    return
  end
  local line = vim.fn.line(".")

  local blame = vim.fn.systemlist({
    "git", "-C", vim.fn.fnamemodify(file, ":h"),
    "blame", "-L", line .. "," .. line, "--porcelain", "--", file,
  })
  if vim.v.shell_error ~= 0 or vim.tbl_isempty(blame) then
    vim.notify("git blame failed", vim.log.levels.WARN)
    return
  end
  local sha = blame[1]:match("^(%S+)")
  if not sha or sha:match("^0+$") then
    vim.notify("Line is uncommitted", vim.log.levels.INFO)
    return
  end
  return sha
end

-- Resolve the merged PR that introduced the line under the cursor.
-- Returns a { number, title, url } table, or nil (after notifying why).
local function pr_for_line()
  local sha = blame_sha()
  if not sha then
    return
  end

  local result = vim.fn.systemlist({
    "gh", "pr", "list",
    "--search", sha,
    "--state", "merged",
    "--json", "number,title,url",
    "--limit", "1",
  })
  if vim.v.shell_error ~= 0 then
    vim.notify("gh pr list failed:\n" .. table.concat(result, "\n"), vim.log.levels.ERROR)
    return
  end
  local ok, data = pcall(vim.json.decode, table.concat(result, "\n"))
  if not ok or type(data) ~= "table" or #data == 0 then
    vim.notify(("No merged PR found for %s"):format(sha:sub(1, 7)), vim.log.levels.INFO)
    return
  end
  return data[1]
end

-- Preview the PR for the current line; optionally open it in the browser.
local function show_pr_for_line(opts)
  local pr = pr_for_line()
  if not pr then
    return
  end
  vim.notify(("PR #%d • %s"):format(pr.number, pr.title))
  if opts and opts.open then
    vim.ui.open(pr.url)
  end
end

local function open_blame_commit()
  local sha = blame_sha()
  if not sha then
    return
  end
  vim.system({ "gh", "browse", sha }, { cwd = vim.fn.expand("%:p:h") }, function(out)
    if out.code ~= 0 then
      vim.schedule(function()
        vim.notify("gh browse failed:\n" .. (out.stderr or ""), vim.log.levels.ERROR)
      end)
    end
  end)
end

return {
  "lewis6991/gitsigns.nvim",
  opts = {
    current_line_blame = true,
    current_line_blame_opts = {
      virt_text = true,
      virt_text_pos = "eol",
      delay = 300,
      ignore_whitespace = false,
    },
    current_line_blame_formatter = "  <author>, <author_time:%R> • <summary>",
  },
  keys = {
    { "<leader>gb", function() require("gitsigns").blame_line({ full = true }) end, desc = "Blame line (full)" },
    { "<leader>gB", function() require("gitsigns").toggle_current_line_blame() end, desc = "Toggle inline blame" },
    -- NOTE: <leader>gP is taken by LazyVim's snacks_picker extra (GitHub PRs);
    -- the line-PR lookup lives on <leader>gL/<leader>gO to avoid the clash.
    { "<leader>gL", function() show_pr_for_line() end, desc = "Preview GitHub PR for current line" },
    { "<leader>gO", function() show_pr_for_line({ open = true }) end, desc = "Open GitHub PR for current line in browser" },
    { "<leader>gC", open_blame_commit, desc = "Open blame commit for current line on GitHub" },
  },
}
