# TaskLine

One task on the board as a row: the title block, then the data cells
from lg up or a line of facts below it, and the move button (halfway down the
right edge on a phone). RowShell makes it clickable and draggable, and the focus ring of the
title button is drawn around the whole row.

Below lg every row is the same 64px, two lines on a grid (#101): the title,
cut to one line, over the line of facts (TaskMetaLine), with the people beside
both: two faces and a count, three faces for exactly three, an empty ring for
nobody. Nothing a task holds adds a line, so a list does not change shape with
its titles. The step header's buttons answer 8px into the first row, and the
arrow has its 44px under that.

`merged` is a pull request that merged while the task is open and the flow
line has a Done step: the prompt to finish it is a line of its own from lg up
and sits in the line of facts below it.

## TaskLine

The board's columns for the move menu: keys, labels, colors, steps.
