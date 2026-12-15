# columnWidths

The board's column widths (title, then people, due, GitHub, AI), kept in
this browser and applied as the --row-cols variable that
every row and the column heads lay out on. A title width of 0 means it fills
the row; once set, the columns sit left and the slack goes to the end.

## COLUMN_WIDTHS_KEY

The column a tight row drops (see .board-rows in styles/global.css).

The AI column, which goes with GitHub while it has nothing to show.

## clampWidth

Column 0 is the title, which has bounds of its own.

## applyWidths

Idempotent, so the heads can call it while rendering and the first paint
already has the stored widths.

Four grids are written, since a hidden column must take its track with it:
all four data columns (--row-cols), without GitHub (-tight), without AI
(-plain) and without both (-bare). The CSS picks one.

## resetWidths

Forget this browser's widths; the mounted heads follow the event.

## headWidth

The rendered width of column `idx` in the board's column heads.

## fitWidth

The widest content of data column `idx` (1 is people) across the rows on
screen and its label, measured with a Range so truncated text reports its
full width.
