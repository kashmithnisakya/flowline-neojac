# GrowText

The task sheet's writing surface (R14 of the polish audit): no border, no
grip, one row tall when empty, and as tall as its text otherwise, so the sheet
reads as the task and not as a form. Every prop goes to the `textarea`.

## GrowText

The height is set from `scrollHeight` after each change of `value`, and again
when the field's width changes (the sheet docks, the window resizes). The
width watch refits on the next frame: refitting inside the observer's own
callback can change the size it reports and log a loop error.
