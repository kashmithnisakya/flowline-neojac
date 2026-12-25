---
name: ui-change
description: The routine for changing or auditing Flowline's UI. Measure the screen on dev, build against the UI rules, verify at every width, theme and input, add a browser gate step, attach before and after pictures. Use when fixing a UI or UX issue, adding or restyling a page or component, or reviewing a screen.
argument-hint: "[issue number or screen]"
---

# A UI change, start to finish

The rules a screen has to keep are in `.claude/rules/ui.md`. They load when a
file under `components/`, `pages/` or `styles/` is opened; read them now if
they have not loaded. This skill is the routine around them. It is what the
fixes for the December 2026 audit (#68) settled into.

Two files sit beside this one: [verify.md](verify.md), what to check before
calling a change done, and [scale.md](scale.md), the sizes to build with.

## 1. Scope it

- One issue, one branch, one PR, base `dev`.
- Read the issue and look at its mockup. Write down its Change list.
- Name what is out of scope and whose issue it is (the audit's 34 findings
  each have one). Fix only what the issue asks, and say what is left.
- Check that an earlier PR the work builds on reached `dev`, not only its own
  base branch.

## 2. Measure it first

A change is a number that moves, so get the number on unchanged `dev`.

- Build `dev` and serve it beside a scratch database with seeded data. The
  repository is public: seeded accounts only, in pictures and in PR text.
- Record numbers, not adjectives: a position in px, a count ("33 of 33 rows
  show an arrow"), the width something needs, how far a jump lands from where
  it should.
- Measure at 390, 1440 and 1920 px, and in the rooms that squeeze the page
  (the chat docked, the task pane docked).
- If the awkward data is missing from the seed (a checklist, a step anyone holds,
  an empty project), add it through the walkers and say so in the PR.

## 3. Decide against the rules

- Where the mockup breaks a rule, follow the rule: the audit's mockups colour
  bars and rings that the colour rule keeps neutral.
- Prefer what exists (`ChecklistCount`, `StepHeader`, `LoadFailed`, `Reveal`,
  `StepIcon`, `ClockIcon` for late, `GrowText` for words that are the task's
  own, `.material` for a bar that pins, `.field-halo` for a field made by hand)
  to a new shape for the same meaning.
- A value from `scale.md` only. A new token goes in `styles/global.css` for
  both themes.

## 4. Build it

`CLAUDE.md` has the project's rules; the ones a UI change trips on most:

- A component is at most 100 lines, with its impl, its notes and its wires.
- Tailwind sees only class names written out whole. A state shared by several
  components is a class in `styles/global.css`.
- An effect that reruns when data changes must not drop what a click just set
  (#77: a reply that changed the counts ended a held mark).
- Hide by opacity when the room must stay; hide by `display` only when the
  track goes too. Something hidden by opacity still takes the pointer: give it
  `pointer-events: none` too (R6).
- A layer's entrance and exit come from the stylesheet's rules on the motion
  tokens. Never set an `animation-duration` on a dialog, sheet or menu (R16).

## 5. Verify it

Work through [verify.md](verify.md) on the built program, and take the same
numbers as in step 2. Then `neojac fmt --check .`, `neojac check flowline` and
`neojac build flowline` with the release CI installs.

## 6. Hold it in the gate

Add a step to `tests/smoke/browser_gate.py` for what the change promises.

- It fails on `dev` and passes on the branch. Run both and keep the failing
  line for the PR.
- It asserts on rendered text, attributes and computed style, driven by real
  clicks and keys.
- It waits for what it depends on. Replies to an earlier step can land late on
  CI and change what the step reads (#77 failed twice this way): wait for the
  toast or the reply, never for a fixed time alone.
- It does not rest on one lucky geometry. If a check depends on the window's
  height, try the heights either side.

## 7. Show it

- Before from `dev`, after from the branch, on the same data, at the same
  sizes. Commit the images to the `pr-screenshots` branch under `issue-N/` and
  link them with `?raw=true`.
- The PR: `Fixes #N.`, then Problem, Cause, Fix, Before / after, Measured,
  Verification, Worth knowing. Tables for anything with two sides.
- Verification lists what was run and its result, and what was not run.
- Worth knowing lists every place the change differs from the issue or its
  mockup, every side effect a reviewer would not guess, and what is left for
  which issue.
- Watch CI to the end. If it fails, reproduce the failure locally before
  changing anything: the first guess at #77's failure was wrong.

## Afterwards

If the fix taught a rule, add it to `.claude/rules/ui.md` with its issue
number. If it taught a check, add it to `verify.md`.
