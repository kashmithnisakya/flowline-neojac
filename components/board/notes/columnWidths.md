# columnWidths

The board's column widths (title, then due, GitHub, AI), kept in
this browser and applied as the --row-cols variable that
every row and the column heads lay out on. A title width of 0 means its
default: as wide as the row allows, up to --row-title in styles/global.css.
The columns sit left after the title and the slack goes to the end of the row.

## COLUMN_WIDTHS_KEY

The key moved to v3 when People became Role, and to v4 when the Role column
went (the step header names the owner), so a kept list of five widths does
not size three columns.

The column a tight row drops (see .board-rows in styles/global.css).

The AI column, which goes with GitHub while it has nothing to show.

TITLE_CAP is the title's track while no width is kept for it: the CSS
variable, so the cap has one definition.

## clampWidth

Column 0 is the title, which has bounds of its own.

## applyWidths

Idempotent, so the heads can call it while rendering and the first paint
already has the stored widths.

Five grids are written, since a hidden column must take its track with it:
all three data columns (--row-cols), without GitHub (-tight), without AI
(-plain), without both (-bare) and Due alone (-lean, the list beside the
docked task pane in a small window). The CSS picks one.

## resetWidths

Forget this browser's widths; the mounted heads follow the event.

## headWidth

The rendered width of column `idx` in the board's column heads.

## fitWidth

The widest content of data column `idx` (1 is the due date) across the rows on
screen and its label, measured with a Range so truncated text reports its
full width.
