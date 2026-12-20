# barFit

The roadmap's titles on their bars (R15). A title goes inside its bar when it
fits; else beside it, after the bar where there is room and before it near the
window's end. A title that fits nowhere goes where the room is widest, the bar
included, and is cut there. Widths are only known once drawn, so
this reads them after the layout and writes `data-fit` (after or before) on the
bar, which `styles/global.css` turns into a place; no attribute is inside.

## fitBars

Clears every bar first, reads every width, then writes, so a pass costs two
layouts however many bars there are.

## watchBars

Fits once and again whenever the grid's width changes; the cleanup it returns
stops the watch. Always a function, so an effect can return it as is.
