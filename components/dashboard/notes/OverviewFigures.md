# OverviewFigures

The Overview's four figures, each its own card, two by two when narrow and
four across at 40rem. `figures` are the rows `figureRows` and `lateFigure`
build; `placeholder` keeps the labels and draws a block for each value, note
and line.

A card is the value at the display size (34) with its eight-week line beside
it (`Spark`), the label under it, then one line of text. The DOM keeps the
`dt` first, so a reader hears the label before the value; `order` puts the
value on top. The line and the note are neutral: only a late fact reads in
danger (the Overdue value, and how late the oldest is).

## FigureNote

The line under the label. It keeps its 18 px whether it has text or not, so a
card is the same height before its history lands, after, and when there is
nothing to say (a first week says so once, in the page's subtitle).
