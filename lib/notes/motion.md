# motion

What a move on the board looks like (#94), and where an opened task comes
from (R20 of the polish audit). A move is written to the page at once, so
without this the row is simply somewhere else, often out of view. `travel` is
called before that write and shows the change when the page has drawn it;
`flyTitle` is called before the board opens a task and carries the row's title
to the sheet's. Nothing here runs under reduced motion.

The time and the curves are the motion tokens in `styles/global.css`:
`--motion-move`, `--ease-spring` for a row that lands and `--ease-accelerate`
for one that leaves; `--motion-sheet` and `--ease-sheet` for the title, the
sheet's own time and curve. The globs are only what is used when a token is
missing.

## SLIDE_PX

How far a row slides toward a step that is out of view before it is gone.

## WATCH_MS

How long `travel` waits for the page to draw the move, and `flyTitle` for the
sheet to show the title, before it gives up.

## msOf

A time token in milliseconds, whether it is written in ms or s.

## travel

Call it before the write that moves the task. It keeps where the row is and a
copy of it, then watches the board's rows (a MutationObserver, which answers
after the page changed and before it is painted, so no frame shows the row
landed and still) and hands over to `shown`. A change that is not this move,
a menu closing in the row, leaves it watching.

## shown

False while the row is the same node in the same place. Once it has moved:

- It landed in view: first, last, invert, play. The row starts where it was
  and springs to where it is, lifted over the rows it passes (`data-travel`).
- It landed out of view, or its step draws no rows (folded, or closed like
  Done): the copy slides out toward the step and fades (`slideOut`), and the
  step flashes in the line bar (`flash`).

In view means between what is pinned above the rows (the step group's
`scroll-margin-top`) and `roomFoot`.

## roomFoot

The bottom of the room the rows have: the phone's tab bar when there is one,
else the window's edge.

## copyOf

A copy of a row that nothing can find or press: no task id, inert, hidden
from assistive tech. A cell the page hides by the row's id is hidden on the
copy by hand.

## slideOut

Puts the copy over the place the row left and sends it toward `goal`: onto a
closed step's header when that is in view (`lands`), else `SLIDE_PX` up or
down. The copy is placed by measuring it, since `.board-rows` is a container
and browsers differ on what a fixed box inside one hangs from.

## fly

One animation on `el`, marked `data-travel` while it runs.

## flashOn

Marks one element `data-flash` for one run of the flash animation, when it is
drawn. A function of its own, so the listener that clears the mark holds this
element and not the last one a loop looked at.

## flash

Flashes the step's tab in the line bar and its track in the phone's strip,
whichever is on screen.

## flyTitle

Call it before the write that opens the task. It keeps where the row's title
is and how it is set, then looks each frame (before the frame is painted) for
the sheet's title holding the same words, and hands over to `landTitle`. A row
that is not on screen, or no title within `WATCH_MS`, flies nothing.

## titleCopy

A copy of the row's title in the row's own type, fixed over it, one line,
cut with an ellipsis, hidden from assistive tech and from the pointer.

## landTitle

Flies the copy to the first line of the sheet's title: it moves and scales by
the two type sizes (13 to 22 px) on the sheet's curve, and in the last quarter
it fades out as the real title fades in, so the change of weight and wrap is
never seen. The sheet may still be sliding in: the place is measured where the
sheet will rest (its layout box, `offsetLeft`, against the box it is drawn
in). Its width runs from the row's cut title to the room the sheet's first
line has.

## lineOf

A computed line height in px, or 1.25 times the size where it is `normal`.
