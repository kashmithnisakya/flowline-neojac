# FilterPanel

The facets side by side. The popover has three columns (People; Priority, Due
and Estimate; Category and Tag), each scrolling by itself when it is long. The
phone's sheet has two (the short lists on the right), so all six are on one
screen and the sheet scrolls as a whole. A column with no facet is not drawn.

Its children go under the last column. The sheet puts the Done checkbox there,
beside the lists: under them it sat below the fold with nothing to say so.

## facetOf

One facet for the panel, as a dict. A held value that is on neither list (a
saved category no task carries any more) is added, so it can be seen and let
go. `spare` is the values kept behind "N more". Without a `tally` the counts
are zeros: the toolbar builds the facets while the panel is closed too.
