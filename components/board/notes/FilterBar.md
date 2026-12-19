# FilterBar

The board toolbar: one Filter popover (active filters read as chips after it),
the slot for saved sets, then the title filter, Display and the count on the
right. Below md it folds into the title filter plus a Filters button, a row the
page shows only once asked for (`BoardActions`).

The counts are asked for (`tally`) only while the popover or the sheet is open:
they cost a pass over the loaded rows a facet.

## countText

The count at the right of the toolbar: "16 open, 4 done", then how many the
filters hide. Open and Done are said apart because the sidebar's count for the
project is the open ones only; one total of both read as a second, different
number for the same thing. Done is left out while the Display menu hides it
(a `doneCount` of -1). The Done figure is the board's window, the last
`doneDays` days, which the count's `title` says; with the earlier Done rows
opened (`doneAll`) it counts those too and the `title` is empty.

## FilterBar

`roles` are the roles that own a step of the flow line, in the line's order.
`sets` is the saved sets menu, which the board owns.
