# RowShell

The interactive frame of a board row: a draggable list item that opens the
task on a click, opens its move menu on M, and places a dragged task beside
it by the half it is dropped on.

Below lg it answers a finger, or a mouse in a window that narrow, instead (R21
of the polish audit, numbers in
`swipeMath`): a swipe left slides the row over `RowSwipe`'s Move and Done, a
press held without moving opens the step menu as M does, and the click that
ends either is eaten, so the sheet does not open under them. A tap on an open
row closes it. The row is not draggable there, so a long press is never taken
for a drag, and `touch-action: pan-y` leaves the page's scroll to the browser.

## RowShell

The row itself is not a control: assistive tech gets its title button
(`data-task-open`, TaskTitle) and the arrow beside it (RowMove). A click
anywhere else in the row is for the mouse only, and hands the title button the
focus. Enter and Space on the title arrive here as its click, so the title
needs no handler of its own and the task opens once.
