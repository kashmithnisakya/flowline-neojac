# TaskTitle

A board row's title block: the step's status icon, the title with its High
flag, checklist ring and count (`ChecklistCount`) and category, and the red reason line under it when the
task is blocked or late. Below lg it is the title alone, on one line that
cuts with an ellipsis: the category and the reason are on the line of facts
under it (TaskMetaLine), so a row is two lines whatever its title (#101).

## TaskTitle

The title is the button that opens the task, so its name is the title alone.
Its click is handled by the row (RowShell). `tabIndex={0}` looks redundant on a
button and is not: Safari's Tab skips a button without one.
