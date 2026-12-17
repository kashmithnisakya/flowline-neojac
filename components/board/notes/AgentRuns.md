# AgentRuns

One task's newest AI run in the sheet, a review or a coding run, with the earlier ones a click
away. Polls while a run is queued or running, and calls `onSettled` when the last
open run settles, so the page can refresh the row's chip. Nothing with no runs.
The first read counts as a settle: the row may predate a run that has since ended.

## AgentRuns

A failed read keeps the runs on screen, says so above them and is tried again
at the same pace, unless the session has ended. `missedAt` is what starts the
timer again: `runs` did not change.


Either way the run moved off or onto the queue: settle the chip later.
