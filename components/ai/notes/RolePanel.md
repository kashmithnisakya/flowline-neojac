# RolePanel

The AI page's responsibilities as one table: a row a role (`RoleRows`, `RoleLine`)
with the steps it owns and a switch per responsibility. Until #82 it was one block a
role, each with a button named "AI code review", eight of them in a workspace with
eight roles (#98). It also owns the editor a row's line opens.

`Paused while AI is off` is in the head, where it takes no room of its own: a note
above the rows would push them down as the first switch is turned on.

## lineOrder

The board's order: the canvas left to right, a tie by `sort_order`.

## RolePanel.giveBack

The editor is opened from state, so it has no trigger to hand focus back to: the
line that opened it takes it, or the row's switch when the line went with a removal.
