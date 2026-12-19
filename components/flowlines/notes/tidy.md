# tidy

Tidy is the Edit toolbar's re-lay (#80). It keeps the board's order: the
board's groups follow `x`, a tie falls to `sort_order`, so a re-lay that
changed either order would reorder the board behind the user's back.

## tidyLayout

Steps are taken in the board's order (`boardOrder`) and columns fill left
to right in that order, so `x` never falls. Steps that share a column must
already rise in `sort_order`, since the tie between them falls to it; one
that does not starts the next column instead.

A line of up to `TIDY_STRAIGHT` steps is one row, a step a column. A longer
one puts two steps in a column: down the first, across, up the second,
across, down the third. That is not decoration. A node is as wide as its
text at any zoom and a label wants about 140 px, so six steps in one row
need over 2,000 px before a label fits between two of them, and at 1440 the
line would shrink to names only. Two a column, the Software team line is
three columns wide and fits at 100% with every label on its arrow. A new
column starts on the row the last one ended on, so the arrow between them
is level.

A side trip is the one step that takes no place in that walk: a step whose
only arrows go out from the step before it and back to it (Design, on the
Software team line). It sits past its step, away from the other row: under
a step on the lower row, over one on the upper row.

The Simple and Software team templates in `constants.jac` are laid out the
way this function lays them, so Tidy on a fresh line changes nothing.

## movedBy

The ids whose place the layout changes. Empty means the line is already
tidy, and the page says so instead of saving.
