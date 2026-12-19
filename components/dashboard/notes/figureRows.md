# figureRows

The Overview's four figures as the rows `OverviewFigures` draws (#84):
`figureRows` builds Done, Added and Open and ends with the Overdue row it is
handed, which `lateFigure` builds. A row is label, value and alarm, plus `note`
(the line under the value), `noteAlarm`, `hint` (what the note compares, as
hover text), `weeks` (the line's values, empty for no line), `weeksLabel` and
`pending` (note and line still loading).

Where each figure's history comes from:

- Done and Added read `TaskHistory` for every project: `finished` and `added`
  per week. The newest week is the week so far, set against all of last week.
- Open is `scope` minus `done` at each week's end, so its newest point is the
  count now and the comparison is like for like.
- Overdue has no history on the server (nothing records how many tasks were
  late on a past day), so it gets no line and no change. Its note is a fact
  the page already holds: how late the oldest task in the due list is.

## FIRST_WEEK

What a figure says when nothing existed before this week (`scope` was 0 at the
end of last week): there is no last week to compare with, and no line.

## lastWeeks

The last `SPARK_WEEKS` values with the newest replaced by the value the tile
shows, so the line's dot and the number never disagree.

## daysLate

How many days the most overdue task in `rows` is late, by the browser's day,
the test the worklist's rows use. Done and undated rows do not count.

## lateFigure

`dueState` is `pending`, `ok` or `failed`. A count of 0 needs no due list.
