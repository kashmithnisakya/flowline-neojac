# FacetList

One facet in the Filter popover and the phone's sheet: a list box of its values,
each with how many loaded tasks have it. One value is held at a time, so it is a
single-select list: a click, Space or Enter picks a row, and picking the held
row lets it go. The arrows, Home and End move the focus without picking, since
a People or Category pick fetches older Done. Tab stops once a list, on the
held row.

`rest` is values no task on the board carries (the workspace's other
categories). They wait behind "N more" in the heading, which stays put when the
rows open under the list. A held one shows either way, in its own place once
they are open.
