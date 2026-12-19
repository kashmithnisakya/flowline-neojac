# TaskMetaLine

A board row's second line below lg, where the data cells do not fit. It is
one line, 22px tall, whatever the task holds, so every row is the same two
lines (#101). In order: the date (`dateFact`: due in words, "No date", or the
day it was done), the checklist's ring and count, the red reason a blocked or
late task carries, then the category, a High flag and the GitHub number. The
text cuts with an ellipsis from its end, so the date is the last thing lost.
The AI chip closes the line and is never cut.

A task whose pull request merged says so here instead ("PR merged · Mark
done", `GitHubChip`), in place of the category, the number and the AI chip:
from lg up that prompt has a line of its own under the row. Its button is the
line's one control: it takes its 44px downwards, over the padding of the row
under it (`[data-row-facts] button` in `styles/global.css`), so a press on the
title above it still opens the task.

The people are not on this line: TaskLine draws them beside both lines.
