# RowSwipe

What a swiped row slides over below lg (R21 of the polish audit): Move, which
opens the step menu, then Done, which moves the task to the Done step through
the board's `moveTo`, so it travels as every other move does. Done is left out
for a task already there or a line with no Done step. The buttons are not Tab
stops: a keyboard has M, and a screen reader the row's own Move button, which
stays in the page though it is not drawn below lg.

## RowSwipe

`width` is how far the row has slid, so the actions show as it uncovers them.
