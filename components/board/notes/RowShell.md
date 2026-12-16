# RowShell

The interactive frame of a board row: a draggable list item that opens the
task on a click, opens its move menu on M, and places a dragged task beside
it by the half it is dropped on.

## RowShell

The row itself is not a control: assistive tech gets its title button
(`data-task-open`, TaskTitle) and the arrow beside it (RowMove). A click
anywhere else in the row is for the mouse only, and hands the title button the
focus. Enter and Space on the title arrive here as its click, so the title
needs no handler of its own and the task opens once.
