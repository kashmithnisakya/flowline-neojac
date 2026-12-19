# The sizes to build with

`styles/global.css` is the source of truth for colour, radius and the layout
tokens. The type table is what the code holds (#86). The spacing table below
is the audit's target (#68): the code still holds more values than it, and
#87 (space) and #88 (control heights) move it over. Until then use a value
from these tables, or match the neighbours of what you are changing. Never
add a value that is on neither.

## Type

| Role | Class | Size / line | Weight | Used for |
| --- | --- | --- | --- | --- |
| Meta | `text-meta` | 12 / 16 | 400 | Captions, column heads, chips, a row's second line |
| Interface | `text-ui` | 13 / 18 | 400, 500 | Rows, nav, buttons, inputs |
| Reading | `text-reading` | 15 / 22 | 400 | Notes, descriptions on a page, empty states, a large button's label |
| Section | `text-section` | 17 / 22 | 600 | Card and panel titles (`.section-title`), a sheet's title |
| Page | `text-page` | 22 / 26 | 600 | Page titles (`.page-title`), the Overview's figures |
| Display | `text-display` | 34 / 38 | 700 | Setup and sign-in. The landing page's headings are fluid, from 34 up |

- These six are the only sizes (#86). The tokens are in `@theme inline` in
  `styles/global.css`; `tests/smoke/scale_check.py` refuses a bracket size
  (`text-[13px]`) or a Tailwind size name (`text-sm`) in our own sources, and
  the browser gate reads the sizes every page draws.
- `components/ui/` writes Tailwind's names, which the theme puts on the same
  scale: `text-xs` 12, `text-sm` 13, `text-base` and `text-lg` 17. `text-base`
  is 17 because the registry's fields wear it below md, and Safari on a phone
  zooms into a field under 16 px.
- A role sets its line height. A `leading-*` beside it still wins.
- Nothing renders under 12 px. Labels are sentence case.
- Geist for the interface; Geist Mono only for data. `.num` gives counts and
  dates tabular figures.

## Space

| Step | Use |
| --- | --- |
| 4 | Icon to its label, chip padding |
| 8 | Between controls in a toolbar, cell gaps |
| 12 | Inside a row or a small card |
| 16 | Card padding, between cards |
| 24 | Page gutter, between groups |
| 32 | Between sections of a page |
| 48 | Top of a page, around an empty state |

## Controls and radius (in the code today)

| What | Value |
| --- | --- |
| A compact control | 28 px (`h-7`): a toolbar, a navigation list, a chip that opens a picker, a segmented control's track (its segments are 24 px inside 2 px of padding) |
| A default control | 32 px (`h-8`): a button, a field, a select, a project's tabs; the registry's default sizes |
| A large control | 40 px (`h-10`): sign-in, setup and the landing page's call to action |
| Not on the scale | 24, 26, 30, 36, 44 and 48 px. The registry's `size="lg"` is 36: do not pass it (#88) |
| A board or roadmap row | 40 px from lg up |
| A touch target below lg | 44 px at least, whatever is drawn (`--tap`, #96) |
| Radius | 4 px keys, 6 px controls and rows, 8 px menus, 12 px dialogs |
| Round | Avatars, dots and progress only |
| Shadow | Floating layers only: menus, dialogs, toasts |

## Layout (tokens in `styles/global.css`)

| What | Value | Token or constant |
| --- | --- | --- |
| The board's title column | at most 40rem | `--row-title` |
| The docked task pane | `min(480px, 32vw)`, where `<main>` is 1056 px or more | `--task-pane`, `DOCK_MIN` |
| The phone's header | 3rem | `--phone-bar` |
| The pinned step line | 2.5rem; the strip below lg 1.25rem, and 2.75rem on the roadmap and a tablet's board | `--line-h` |
| The board's column heads, pinned under the step line | 1.75rem | `--heads-h` |
| The row grid | five variants, by which columns show | `--row-cols`, `-tight`, `-plain`, `-bare`, `-lean` |
| The phone layout | below lg (1024 px) | |
| Reading text | at most 66ch (the audit's target) | |

## Surfaces

| Surface | Token | Use |
| --- | --- | --- |
| Canvas | `--bg-canvas` | The page |
| Card | `--bg-elevated` | Cards, tables and panels, with a hairline: `bg-card`, `.surface` (#89) |
| Well | `--bg-surface` | Table heads, selected rows, inset groups |
| Sidebar | `--bg-sidebar` | Navigation only |
| Floating | `--bg-elevated` and a shadow | Menus, dialogs, toasts |
| Hover, selected | `--bg-hover`, `--bg-selected` | A row under the pointer, the open row |

## Colour that means something

| Colour | Shows on | Nothing else |
| --- | --- | --- |
| The accent | The primary button, focus rings, checked controls, the logo | No accent text, borders or fills elsewhere |
| A step's colour | Its 14 px status icon | No washes, pills or tinted bands |
| Dashed teal (`--ai`) | What AI drew or is working on | No other dashed outline |
| `--danger` | Late, blocked, a destructive action | |
| Neutral (`--text-tertiary`, `--border`) | Bars, rings, tracks, empty shapes | |

Contrast is measured, not assumed: text 4.5:1 and a meaningful shape 3:1 on
every surface it can sit on, in both themes.
