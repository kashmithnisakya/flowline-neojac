# OverviewFigures

The Overview's four figures in one panel, two by two when narrow. `figures`
are the rows `figureRows` and `lateFigure` build; `placeholder` keeps the
labels and draws a block for each value, note and line.

A cell is its label, the value with its eight-week line beside it (`Spark`),
and one line of text under them. The line and the note are neutral: only a
late fact reads in danger (the Overdue value, and how late the oldest is).

The panel goes four across at 40rem, where a cell has 128 px for its note:
"down 112 on last week" is 122 px. Below that it is two by two.

## FIGURE_LABELS

Hairlines between cells, per cell, for both the 2 and the 4 column grid.

## FigureNote

The line under a value. It keeps its 18 px whether it has text or not, so a
cell is the same height before its history lands, after, and when there is
nothing to say.
