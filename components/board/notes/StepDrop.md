# StepDrop

A step's section on the board and its drop target, shared by a step with
rows and an empty one (its header alone), so both take a dropped task the
same way. `folded` is that empty state, `data-fold` on the section.

Its scroll margin is the height of what is pinned above the list (the step
line, then the column heads from lg up, the phone's header below). The step
line reads it both to land a jump and to tell which step is in view.

## StepDrop

A row inside the section fires dragleave on it too.
