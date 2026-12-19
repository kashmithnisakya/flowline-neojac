# facets

What a board row counts as under each filter facet. The row filter, the counts
in the Filter popover and a facet typed into the search all ask it here, so a
count is always what picking that value leaves.

`DUE_CHOICES` is the Due facet: the stored value and its label. `week` is the
calendar week, Monday to Sunday, the week the Overview counts by, so a task due
earlier this week and still open is both overdue and due this week.

`TYPED_KEYS` maps a typed word to a facet and `DUE_WORDS` the words `due:`
takes (`today` is typed only).

## begins

A typed value matches a word it starts: `priority:h` is High. Nothing typed
matches nothing.

## dueIs

Overdue is `dueTone`'s, the rule the row and the step header draw by, so a Done
task is never overdue. The weekday comes from the date at local midnight, like
`daysUntil`.

## rowHas

One stored value of one facet against a row. A key it does not know passes.
A row's role is the owner of the step it sits in, which the page reads off its
flow line and hands in, so a moved row counts under its new role at once.

## readQuery

The search text split into title words and typed facets. A value in quotes
keeps its spaces (`role:"product engineer"`), a known key with no value yet is
dropped, so the board does not blank while it is being typed, and a word with
an unknown key stays title text. With nothing typed as a facet the text comes
back as it was.

## typedOne

A typed value is looser than a picked one: a role, category or tag that
contains it, a priority or Due word it starts.

## typedHit

Every typed facet must hold.
