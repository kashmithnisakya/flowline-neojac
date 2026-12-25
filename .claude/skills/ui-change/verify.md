# What to check before a UI change is done

Run these on the built program (`neojac build flowline`, then serve it), not
on a mental model of the code. Skip a row only when the change cannot reach
it, and say in the PR what was skipped.

## Sizes and rooms

| Check | Why |
| --- | --- |
| 390 x 844 | The phone layout (everything below lg, 1024 px) |
| 820 px | Still the phone layout, with room to spare |
| 1024 px and 1280 px | The board's header wraps its tools to a second row below 1120 px of header (R12); 1280 is the narrowest window where the task pane docks |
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
| Gestures | Below lg, swipe a row left (Move, Done), hold it for the step menu, tap it for the sheet; a scroll that starts on a row still scrolls. Chromium's `Input.dispatchTouchEvent` drives it (`phone_swipe_once`); a mouse in a narrow window does the same (R21) |
| Touch targets | Below lg, 44 px each (#96). Measure what answers a press (`elementFromPoint`, from the middle outwards), not the box: `SHORT_TARGETS` in the browser gate does it. Add a new page, menu or dialog to `touch_targets_once` |
| Reduced motion | Animations stop, the title's flight to the sheet too (R20) |
| Entrances | A dialog, a sheet and a menu take the motion tokens' time (`getAnimations()` on the open layer); none sets its own (R16) |
| Focus | A field draws the halo and keeps its border colour; a button keeps its outline (R2) |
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
| A step anyone holds, the longest role name | The group header's owner ("Anyone") and its truncation (#194, R3) |
| A checklist at 0, part and all done | Counts and rings |
| High priority, late, due today | The alert line; High in ink, late in red with the clock mark (R1) |
| A task waiting on review, a blocked task | The Overview's lists and its headline sentence (#69, R17) |
| A workspace in its first week | One line in the Overview's subtitle, charts from the first week with data (R7) |
| Two or more projects | Scope, the default project, the sidebar's counts |
| Every Settings section, from ⌘, and from an old `/workspace?tab=` address | The window keeps its size, nav and title; the page under it stays (R13) |
| A line that must stay one line (a section's help, a title) | It fits with 5% to spare: measure it `white-space: nowrap`, since another engine draws it wider (#220) |
| GitHub and AI off, then on | Columns that come and go |

## States

| Check | Why |
| --- | --- |
| First load | Skeleton, then content, with no blank frame between |
| A phone page scrolled | The h1 scrolls under the bar and the bar's title fades in; back at the top it fades out (R6) |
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
- A material (`backdrop-filter`) shows through as the canvas colour at an alpha:
  a probe that reads a background as "no fill" accepts the canvas at any alpha.
- A layer at opacity 0 still takes the pointer, and `elementFromPoint` finds it:
  give it `pointer-events: none` or a target beside it measures short.

## What to write down

- The same numbers as before the change, side by side.
- Page errors and console errors across the whole run: none.
- The gate's result on the branch, and its failing line on `dev`.
- What was not run, and why that is safe.
