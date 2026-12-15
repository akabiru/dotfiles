---
name: product-discovery
description: Take a new product idea from a rough pitch to a planned first slice in a fresh repo: grill the product, zoom in on the design, grill the stack, plan slice 1, hand off.
disable-model-invocation: true
---

# Product discovery

Discovery runs in **phases**, product before technology: what it is and what it looks like are settled before anything is chosen to build it. The user makes every decision; you find every fact. Each phase ends on a written artifact and the user's go-ahead, never on your own judgement that it feels done.

Throughout:

- Write decisions down the moment they settle: terms in `GLOSSARY.md`, hard-to-reverse choices as ADRs in `docs/adr/` (the `mattpocock-skills:domain-modeling` skill owns both formats).
- Keep the user's constraints in their own words, quoted, in the brief. Security and privacy lines ("never auto-approve production") are requirements, not tone.
- Verify a claim about any tool the product builds on against its source or a real run before asserting it, in a review or a prompt alike.
- After every correction, add a lesson to `tasks/lessons.md`.
- Prototypes and fixtures use fake names, hosts, IPs and secrets.

## 1. Learn the ground

Read the underlying tool's docs and source, and the products the user compares it with. Done when you can state, with sources, what the tool already does, what is missing, and what the comparison products do about it.

## 2. Grill the product

Invoke `mattpocock-skills:grill-with-docs` on the pitch. Grill positioning, audience, scope for v1 (what is decorated as-is versus added later), the domain language, and the safety model. Stay out of technology: when a question needs a stack to answer, park it for phase 4.

Done when the frontier is empty and these exist: `GLOSSARY.md`, the ADRs the grilling produced, a **coverage map** (every capability of the underlying tool mapped to a screen, a copyable command, or "later"), and a **prototype brief** (screens, fixtures, rules, and the stages of phase 3).

## 3. Zoom in on the design

Invoke `design-zoom-in` with the prototype brief. Record each pick in the brief's decisions section as it lands. Anything the design reveals about the product goes back into the glossary or an ADR.

Done when the clickable flows are reviewed and the user calls the prototype done.

## 4. Grill the stack

Invoke `mattpocock-skills:grilling` in rounds, starting from the settled product. The tree usually covers: language and framework, how the product talks to the underlying tool, the security boundary and credentials, data model and retention, distribution and packaging, local versus hosted, extension points and seams for later modes (teams, SaaS), licence and brand, repo layout, CI and releases, and what "slice 1 done" means. Check names, versions and availability (package registries, framework releases) yourself before asking.

Done when the frontier is empty, every answer is an ADR or a glossary change, and the user confirms the shared understanding.

## 5. Plan slice 1

Write `tasks/todo.md`: the slice's done condition, the facts found, and numbered steps that each end in a checkpoint. Step 0 is a throwaway spike on the riskiest unknown, run before anything depends on it. List what the slice leaves out.

Done when the user approves the plan and the spike's findings are written under step 0.

## 6. Start the repo and hand off

With the user reviewing each command first: generate the project, add licence and contribution files, move the glossary, ADRs and `tasks/` into it, write a short `CLAUDE.md` pointing at them with the rules every change must keep, make sure the repo tracks it, and commit. Copy memories that should follow the work into the new folder's memory directory, since memory is stored per folder.

Done when the repo builds, its checks pass, and the user has the first prompt for the implementation session.
