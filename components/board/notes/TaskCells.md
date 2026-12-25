# TaskCells

A board row's data cells from lg up: the due date, the GitHub number and the AI
chip, on the same grid as the column heads. The role that owns the row's step
is not a cell: every row of a group shares it and the step header names it once
(R3 of the polish audit), so the title gets the room. A coding agent at work
shows as the AI column's dashed "Coding" chip.

## roleOf

The role a step's owner names: "" for `anyone`. The board's role facet reads
it (`roleOfRow`); no row draws it.

## githubColumn

Whether the GitHub column has anything to show: the workspace is connected,
or a loaded row carries an issue or pull request number (a link typed by hand
counts). The page marks `.board-rows` with the answer and the CSS in
styles/global.css drops the column, head and track together.

## aiColumn

The same for AI: a step has an agent (the workspace view names a step's agent
only once the agents have started), or a loaded row carries a run or a settled review.
Both read every loaded row, filtered out or not, so a filter never makes a
column come or go.

## GROUP_COLUMNS

The row grid: glyph, title, the three cells, the move button. The widths are
--row-cols (styles/global.css), which ColumnHeads resizes.

The same grid from lg up, written out whole so Tailwind generates it.
