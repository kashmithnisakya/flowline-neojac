# ColumnHeads

The board's column labels from lg up, once above every step group, on the
same grid as a task row's cells. The title and each data column have a
handle on their right edge: drag it (or use the arrow keys) to resize that
column alone, double-click to fit (the title goes back to its default). They
stay pinned under the step line (`--line-h`). Their left padding is a row's
plus the 24 px a step indents its rows (StepGroup), so each label stays over
its cells.

## ColumnHeads

The Display menu's reset ends in a `flowline:columns` event.

At its default the title gives way to the other columns in a narrow board,
so the first resize fixes the title where it is and the dragged edge follows.

The title's fit is its default again: up to the cap, less in a narrow board.
