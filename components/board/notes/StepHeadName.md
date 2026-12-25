# StepHeadName

## StepHeadName

The part of a step header that names the step. `note` takes the count's
place where a number would mislead: Done hidden by Display is "hidden", not
0.

The name is a section title (17 px), a step above the rows' 13 px, so a
group reads apart from its rows (#214). The count sits on the name's baseline.

The count is keyed on its value, so a new count fades in (`.count-in`) as the
line's does.
