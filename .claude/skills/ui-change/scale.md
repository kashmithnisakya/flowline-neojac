# The sizes to build with

`styles/global.css` is the source of truth for colour, radius and the layout
tokens. The type, spacing and control tables are what the code holds (#86,
#87, #88); fourteen element sizes sit off the spacing table, listed under it.
Use a value from these tables. Never add a value that is on none.

## Type

| Role | Class | Size / line | Weight | Used for |
| --- | --- | --- | --- | --- |
| Meta | `text-meta` | 12 / 16 | 400 | Captions, column heads, chips, a row's second line |
| Interface | `text-ui` | 13 / 18 | 400, 500 | Rows, nav, buttons, inputs |
| Reading | `text-reading` | 15 / 22 | 400 | Descriptions on a page, empty states, a large button's label (the task sheet's notes are `text-ui`) |
| Section | `text-section` | 17 / 22 | 600 | Card and panel titles (`.section-title`), a step's name over its rows (#214), the phone bar's title |
| Page | `text-page` | 22 / 26 | 600 | Page titles (`.page-title`) from lg up, the task sheet's title (R14), setup's (#270) |
| Display | `text-display` | 34 / 38 | 700 | Sign-in, the Overview's figures (R17), a page's h1 below lg (R6). The landing page's headings are fluid, from 34 up |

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

- **The ratchet (#87).** `python3 tests/smoke/scale_check.py` counts every gap
  and padding class off these steps in our own sources and fails when the count
  is above `SPACE_BASELINE` in that file. A change that folds some lowers the
  number in the same commit. `--space 6,10` lists the uses of a step.
- **One pair, one gap (#87).** The rhythm values (6, 10 and 20 px) were
  folded by what they sit between, so a pair reads the same on every screen:

  | Between | Gap |
  | --- | --- |
  | A status mark (check, lock, clock, alert) and meta text | 4 |
  | A step's icon, a legend's key or a 14 px icon and its label | 8, as in `StepHeader` |
  | A label and the field under it | 8 |
  | A menu item's text and its edges | the registry's: `py-1`, the content `p-1` |
  | A segment's label and its edges | 12 (`px-3`) |
  | A row of text and its edges | 12, or the row's `min-h` |
  | A dialog's or a sheet's edge and its content | 16, the registry dialog's `p-4` and the task sheet's `px-4` |
  | Groups in a panel, a section under a rule | 24 |

- **2 px is kept, for an inset inside a control**: a segmented control's
  padding around its segments, two lines of one label, a chip's top and bottom.
  It is not a gap between things, and the ratchet does not count it.
- **The fourteen left are not rhythm.** Each is another element's size: the
  room a field keeps for its button (`pr-11`, `pr-14`), a line set under a row's
  title (`pl-10`, `max-lg:pl-7`), a flow line node's 8 px less its 1 px border
  (`py-[7px]`, `NODE_PAD_Y`), or the landing page's wide gutters
  (`lg:px-10` to `2xl:px-20`, the hero's `gap-10`) and 64 px sections. They are
  counted and stay; anything new is on the scale.

## Controls and radius (in the code today)

| What | Value |
| --- | --- |
| A compact control | 28 px (`h-7`): a toolbar, a navigation list, a chip that opens a picker, a segmented control's track (its segments are 24 px inside 2 px of padding) |
| A default control | 32 px (`h-8`): a button, a field, a select; the registry's default sizes |
| The project's tabs | a 32 px well holding 28 px segments in 2 px of padding; the chosen one a card on a hairline, no shadow (R12) |
| A large control | 40 px (`h-10`): sign-in, setup and the landing page's call to action |
| Not on the scale | 24, 26, 30, 36, 44 and 48 px. The registry's `size="lg"` is 36: do not pass it (#88) |
| A board or roadmap row | 40 px from lg up |
| A touch target below lg | 44 px at least, whatever is drawn (`--tap`, #96) |
| Radius | 4 px keys, 6 px controls and rows, 8 px menus, 12 px dialogs |
| Round | Avatars, dots, progress and the roadmap's Today pill (R1) only |
| Shadow | Floating layers only: menus, dialogs, sheets, toasts, all on the one layered `--shadow-float` (R16) |

## Layout (tokens in `styles/global.css`)

| What | Value | Token or constant |
| --- | --- | --- |
| The board's title column | at most 40rem | `--row-title` |
| The docked task pane | `min(480px, 32vw)`, where `<main>` is 1056 px or more | `--task-pane`, `DOCK_MIN` |
| The phone's header | 3rem | `--phone-bar` |
| The pinned step line | 2.5rem; the strip below lg 1.25rem, and 2.75rem on the roadmap and a tablet's board | `--line-h` |
| The board's column heads, pinned under the step line | 1.75rem | `--heads-h` |
| The row grid | the icon, the title, Due 84, GitHub 84, AI 132 and the trailing room; five variants, by which columns show (no Role column since R3) | `--row-cols`, `-tight`, `-plain`, `-bare`, `-lean` |
| The board's header row | one row from 1120 px of header up, the tools wrapping under the tabs below it (R12) | `.project-head`, a container query |
| The Settings window | 880 by at most 720 px from md up, a 200 px section list beside the section; below md a full-screen sheet (R13) | `SettingsWindow` |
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
| Material | a surface's colour at 72% with a blur | The pinned step line and step headers, the column heads, the phone's header (`.material`), the sidebar (`.material-sidebar`), popovers and menus (R19) |
| Hover, selected | `--bg-hover`, `--bg-selected` | A row under the pointer, the open row |

## Colour that means something

| Colour | Shows on | Nothing else |
| --- | --- | --- |
| The accent | The logo, checked controls, the focus halo (`--focus-halo`, 28%) | No accent text, borders, fills or buttons elsewhere (R1) |
| Ink (`--action`) | The primary button, one in a view; the roadmap's Today | Inverted in the dark theme: #1C1C1A on light, #EDEDEA on dark (R1) |
| A step's colour | Its 14 px status icon | No washes, pills or tinted bands |
| Dashed teal (`--ai`) | What AI drew or is working on | No other dashed outline |
| `--danger` | Late (with the clock mark), blocked, a destructive action | High priority is ink, never red (R1) |
| Neutral (`--text-tertiary`, `--border`) | Bars, rings, tracks, empty shapes | |

Contrast is measured, not assumed: text 4.5:1 and a meaningful shape 3:1 on
every surface it can sit on, in both themes.
