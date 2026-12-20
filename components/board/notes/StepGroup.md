# StepGroup

One flow line step on the board: its header, then its tasks as rows while
open. A task dropped on the group moves to this step (StepDrop); the Done
group passes its history footer.

## StepGroup

The rows sit 24 px in (`pl-6`), so a row's icon is under its step's icon and
not under the chevron (#214). ColumnHeads moves by the same 24 px.

The rows are a list. `role="list"` is explicit because Safari stops calling a
list one when it is drawn without bullets.

`fold` marks a step with nothing to show: "empty", or "hidden" for Done
hidden by Display, and "" for a step with something to show. Such a step
is its header alone (#211). The page decides, since only it knows whether
the Done footer shows.
