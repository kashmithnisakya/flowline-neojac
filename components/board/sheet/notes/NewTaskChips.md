# NewTaskChips

The new-task dialog's row of chips: project, the step it lands on, due date,
priority, and More for the rarer fields. Every field is one solid chip;
More has no border, since it is not a field.

Nothing in the row moves when a field is picked (#10): the chips whose
text a pick changes (step, due date, priority) are at least as wide as
their widest value ("Wed, May 20", 131 px, is the widest date). From sm up More sits
at the row's end, outside the chips that wrap; below sm it follows them, so
a phone keeps two lines. The project's name stops at 12rem with an ellipsis.
