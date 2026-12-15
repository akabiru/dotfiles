---
name: design-zoom-in
description: Run UI design as zoom-in stages, each ending in the user's pick: low-fi structural variants, then design language, then hi-fi, then states, then flows. Use when briefing a design tool or canvas, prototyping screens, or reviewing design output.
---

# Design zoom-in

Design converges like a camera zooming in: each **stage** settles one kind of decision, shows a few genuinely different options, and ends on the user's **pick**. Later stages inherit every pick; they never reopen it or jump ahead of it.

## Before stage 1

Gather the inputs the stages draw on: screens and the job each does, realistic fixtures, product rules already decided (palette, accessibility, copy, safety). Fixtures use fake names, hosts, IPs and secrets throughout. Done when every screen has fixture content and the rules are written in one brief.

## Stages

1. **Layout variants (low-fi).** Grayscale wireframes, placeholder type, no palette. Three structurally different approaches to the same 2-3 key screens: navigation, how objects nest, where commands and status live, density. Label each with its idea in one line.
2. **Design language.** The picked layout rendered in 2-3 design systems with the palette mapped onto each one's tokens. Same screens, same content, so the only difference is the system.
3. **Hi-fi core screens.** The core screens in the picked system.
4. **States and the rest.** Remaining screens, every state (empty, loading, error, each status), the second theme, an accessibility pass.
5. **Clickable flows.** The key journeys wired end to end.

A stage is done when the user has picked. Write the pick and its reasons into the brief's decisions section before writing the next stage's prompt.

## Writing a stage prompt

One prompt per stage, scoped to that stage only: what to show, what to vary, what is already decided (with the picks so far), and what to leave for later stages. When the user pastes prompts into a design canvas themselves, hand over the prompt as one copyable block.

## Reviewing a stage's output

Read the output itself (the artifact's files, a render, or a screenshot), not a summary of it. Check it against:

- **The stage's scope**: it varied what this stage varies and held earlier picks fixed.
- **Product truth**: every behaviour a screen implies (what a button runs, what a state means) matches the real system. Verify claims about the underlying tool before asserting them in a review; a wrong correction costs the design a rework.
- **Quiet over explicit**: reach for the lightest cue that meets accessibility (an icon with an accessible name over a text label). Cut anything that restates context the screen already shows; add precision only where its absence would mislead.
- **Safety rules**: no real hosts or secrets, no secret values, not even masked.

Report what to keep, what to fix, and the recommended pick with its reason, then wait for the user's pick.
