# RowMove

A row's move control: the arrow button, and the step menu in its place
while open (M on a focused row opens it too). The menu mounts only while
open, so a long board renders one menu at most.

## RowMove

The row may sit in another group after a move, so focus goes back by id
rather than through a ref: to the arrow when the arrow opened the menu, else
to the title. The arrow is named for its task ("Move Fix the login") and is a
Tab stop of its own; its `tabIndex={0}` is for Safari (see TaskTitle).

## TRIGGER

`row-move` is what styles/global.css hides at rest: from lg up the arrow shows
while its row is hovered or holds keyboard focus and while its menu is open,
and where the pointer cannot hover it always shows. It is hidden by opacity,
so its track stays and nothing moves when it appears. Below lg it is not drawn
at all (R21): a swipe and a long press replace it, and it stays in the page as
the menu's anchor and as the screen reader's Move button.
