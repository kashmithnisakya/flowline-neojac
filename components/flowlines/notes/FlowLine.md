# FlowLine

The Flow view of the flow line page (R18 of the polish audit): every step on
one line in the board's order, read left to right, drawn by `lineplan`. Like
the lane view it is presentational: the pan comes in as data, every gesture
is the page's, and it hands the page the drawn rects and the extent
(`layoutRef`) so the page fits and pans to exactly what is on screen.

There is no zoom on the line. Its words stay at their size, never under
12 px, and a line wider than its frame pans sideways instead.

## FlowLine

`order` is the board's (the page's `colKeys`). `room` is the frame's width
less its padding, so a short line spreads over a wide frame.

The sizes come from `lineunits`, measured on a canvas; once the web fonts
arrive, the cache is dropped and the line measured again so the pitches fit
the real text. `LineWires` draws the arrows, `Station` each step.

A line wider than its frame (`frameW`) fades the side that holds more
(`.line-fade`, `data-more`), as a scrolling strip does (#102). The fade is
on a layer over the canvas colour, so only the drawing fades.
