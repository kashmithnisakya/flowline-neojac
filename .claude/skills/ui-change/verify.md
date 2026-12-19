# What to check before a UI change is done

Run these on the built program (`neojac build flowline`, then serve it), not
on a mental model of the code. Skip a row only when the change cannot reach
it, and say in the PR what was skipped.

## Sizes and rooms

| Check | Why |
| --- | --- |
| 390 x 844 | The phone layout (everything below lg, 1024 px) |
| 820 px | Still the phone layout, with room to spare |
| 1280 px | The narrowest window where the task pane docks |
| 1440 px and 1920 px | The common laptop and a wide screen |
| The chat docked (from 1280 px) | It takes its width from `<main>`, so the page is narrower than the window |
| The task pane docked | The board keeps `--task-pane` free; rows reflow |
| 1280 px with the chat docked | The tightest desktop room: 648 px of board |

## Themes and inputs

| Check | How |
| --- | --- |
| Light and dark | Both palettes. Measure contrast on the hovered and the selected row too |
| Mouse | Hover, then leave: nothing sticks and nothing moves |
| Keyboard | Tab to it, Enter or Space, Escape, the page's shortcuts (M, N, /). Focus returns where it came from |
| Touch | A browser context with `has_touch` and `is_mobile`: `(hover: none)` holds there, and a tap must reach every action |
| Touch targets | Below lg, 44 px each (#96). Measure what answers a press (`elementFromPoint`, from the middle outwards), not the box: `SHORT_TARGETS` in the browser gate does it. Add a new page, menu or dialog to `touch_targets_once` |
| Reduced motion | Animations stop |
| Firefox and WebKit | Playwright installs both. Plain Tab, a drag and a click, when the change touches a control (#97). The whole gate runs in one with `FLOWLINE_GATE_BROWSER=webkit` |
| Assistive tech | Read the names in the accessibility tree and run axe-core on `main`: no `nested-interactive` (#97) |

## Data

| Check | Why |
| --- | --- |
| A project with no task | The empty state, and every step at its header alone |
| One task | The page that does not scroll |
| Forty or more tasks | The page scrolls: pinned bars, jumps, the page's end |
| A very long title, a short one | Truncation and the room beside it |
| A 600 character word and a wide table, where a person or an agent writes the text | The box stays inside what holds it: compare their right edges, not the text against the box (#140) |
| A save the server refuses, with the form at its longest | The reason is on screen: check that it is in the viewport, not only in the page (#141) |
| A step anyone holds, the longest role name | The empty Role cell and the chip's truncation (#194) |
| A checklist at 0, part and all done | Counts and rings |
| High priority, late, due today | The alert line and its colour |
| A task waiting on review, a blocked task | The Overview's lists (#69) |
| Two or more projects | Scope, the default project, the sidebar's counts |
| GitHub and AI off, then on | Columns that come and go |

## States

| Check | Why |
| --- | --- |
| First load | Skeleton, then content, with no blank frame between |
| A refetch | Rows stay; nothing re-skeletons |
| A failed load (offline, 500, a reply of the wrong shape) | The panel says which, and offers what can work |
| A filter or search with no match | It says so, and does not look like an empty project |
| A slow reply | An optimistic change must not flicker back when the reply lands |

## Things a headless browser gets differently

- A scripted `focus()` counts as keyboard focus (`:focus-visible` matches).
- A native `title` tooltip is not drawn in a screenshot: quote the attribute.
- A mouse drag starts if the pointer moves in small steps. Headless WebKit
  sends no `drop`; there, and in the gate, send drag events that share one
  `DataTransfer`.
- `console` and `errors` keep what earlier pages said: clear them before the
  step being judged.

## What to write down

- The same numbers as before the change, side by side.
- Page errors and console errors across the whole run: none.
- The gate's result on the branch, and its failing line on `dev`.
- What was not run, and why that is safe.
