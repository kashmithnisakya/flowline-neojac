# RowMove

A row's move control: the arrow button, and the step menu in its place
while open (M on a focused row opens it too). The menu mounts only while
open, so a long board renders one menu at most.

## RowMove

The row may sit in another group after a move, so focus goes back to
it by id rather than through a ref.

## TRIGGER

`row-move` is what styles/global.css hides at rest: the arrow shows while its
row is hovered or holds keyboard focus and while its menu is open. Where the
pointer cannot hover (a touch screen) it always shows. It is hidden by opacity,
so its track stays and nothing moves when it appears.
