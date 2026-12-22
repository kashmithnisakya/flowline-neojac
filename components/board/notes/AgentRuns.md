# AgentRuns

One task's newest AI run in the sheet, a review or a coding run, with the earlier ones a click
away. Polls while a run is queued, running or waiting, and calls `onSettled` whenever a run's
status changes, so the page can refresh the row's chip: a run that starts or stops waiting
changes it too. Nothing with no runs. The first read counts as a settle when nothing is open:
the row may predate a run that has since ended.

## AgentRuns

A failed read keeps the runs on screen, says so above them and is tried again
at the same pace, unless the session has ended. `missedAt` is what starts the
timer again: `runs` did not change. `seen` holds each run's id and status from the
last read, which is how a change is told. An answer to an ask reads the runs again at
once.
