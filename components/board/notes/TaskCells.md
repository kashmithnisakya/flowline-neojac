# TaskCells

A board row's data cells from lg up: people, due date, the GitHub number and
the AI chip, on the same grid as the column heads. A task nobody holds shows
`EmptyAvatar` in the people cell.

## githubColumn

Whether the GitHub column has anything to show: the workspace is connected,
or a loaded row carries an issue or pull request number (a link typed by hand
counts). The page marks `.board-rows` with the answer and the CSS in
styles/global.css drops the column, head and track together.

## aiColumn

The same for AI: a step has AI on it (the workspace view lists a step's AI
only while AI is on), or a loaded row carries a run or a settled review.
Both read every loaded row, filtered out or not, so a filter never makes a
column come or go.

## GROUP_COLUMNS

The row grid: glyph, title, the four cells, the move button. The widths are
--row-cols (styles/global.css), which ColumnHeads resizes.

The same grid from lg up, written out whole so Tailwind generates it.
