# FilterBar

The board's tools, drawn twice by the page through `place`. In the header
(`"head"`, from md up, R12 of the polish audit) they are one Filter popover
(active filters read as chips after it), the slot for saved sets, Display, then
the title filter, all in the header's one row beside New task and Chat. Below
md (`"body"`) they fold into the title filter plus a Filters button, a row the
page shows only once asked for (`BoardActions`), and the Filters sheet.

The board prints no count line: the sidebar shows the project's open count,
and the Filter popover and sheet say what the filters hide.

The counts are asked for (`tally`) only while the popover or the sheet is open:
they cost a pass over the loaded rows a facet.

## countText

The count the Filter popover and sheet show: "16 open, 4 done", then how many
the filters hide. Open and Done are said apart because the sidebar's count for the
project is the open ones only; one total of both read as a second, different
number for the same thing. Done is left out while the Display menu hides it
(a `doneCount` of -1). The Done figure is the board's window, the last
`doneDays` days, which the count's `title` says; with the earlier Done rows
opened (`doneAll`) it counts those too and the `title` is empty.

## FilterBar

`roles` are the roles that own a step of the flow line, in the line's order.
`sets` is the saved sets menu, which the board owns.
