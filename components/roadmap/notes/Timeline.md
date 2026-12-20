# Timeline

The roadmap grid: the week row, then one group per step in the board's
column order. Positions are percentages of the window. A week line keeps 52px, so
four weeks fit a phone and a longer window scrolls sideways inside the grid,
opening with today in view.

## RoadmapTimeline

Step groups from the page (see RoadmapGroup), empty ones left out.

The first load: skeleton groups shaped like the last visit, under a week row that
names no week, since the server has not said which weeks hold the work.

Keep the groups' shape for the next first-load frame.

When the grid overflows (a phone), open with today a third of the way
across the visible weeks rather than at the window's left edge.

Place each bar's title inside it or beside it once the widths are known
(`watchBars`), in a layout effect so no frame shows a title cut in its bar
that is about to move out of it.
