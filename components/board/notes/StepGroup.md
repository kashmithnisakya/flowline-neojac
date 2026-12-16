# StepGroup

One flow line step on the board: its header, then its tasks as rows while
open. A task dropped on the group moves to this step (StepDrop); the Done
group passes its history footer.

## StepGroup

The rows are a list. `role="list"` is explicit because Safari stops calling a
list one when it is drawn without bullets.

`fold` is the sentence an empty step shows in place of its header and
rows (EmptyStep), and "" for a step with something to show. The page
decides, since only it knows whether the Done footer or a proposal shows.
