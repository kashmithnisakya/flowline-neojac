# roadmap

The roadmap's one read: every task with a start or due date that touches
the window, earliest first.

## ROADMAP_MAX_ROWS

How long a Done task stays in the board's working set.

## FIT_MIN_DAYS

A fitted window is never closer than four weeks, the closest size the page
offers, nor longer than a reach of twelve weeks either side of today.

## RoadmapData.from_date

The tasks whose span overlaps the window, with that span (`starts` /
`ends` index-aligned with `rows`), plus the open tasks with no dates.
`outside` is the open dated tasks these weeks leave out, so the page can say so.
`counts` is the line bar's: the working set per step, dated or not.

## line_counts

The line bar's numbers, by the board's rule: open plus recent Done on each step
(each status, with no flow line), so the two pages never disagree.

## task_span

A task's place in time: its start and due dates, each falling back to the
other. ["", ""] when neither is set.

## dated_spans

The spans a window is fitted to. A date out of any calendar ("9999-12-31" for
never) is left out: shifting it by a day would raise.

## fit_window

The whole weeks that hold every span, with a day to spare at each end, so no
bar touches an edge. Work spread over more than 24 weeks (one forgotten ticket
from last year is enough) is fitted to what lies within twelve weeks of today,
else the rest shrinks to slivers; with nothing that near, to what lies within
twelve weeks of the earliest. A fit under four weeks grows towards today.

## RoadmapSnapshot.from_date

One project's roadmap for [from_date, to_date], at most
ROADMAP_MAX_ROWS rows; a foreign or unknown project reads empty. With no
window (or a bad one) it is fitted to the open tasks' dates, or to the recent
Done ones' when nothing open is dated. Only open tasks and the
Done tasks whose dates touch the window are loaded, never the history.

## RoadmapSnapshot.plan

`open` is the project's open tasks; its Done candidates are read
workspace-wide and kept by their project link. No project, no rows.
