# StepHeader

A step group's header: 36px, the page's own colour over a hairline, holding
the collapse chevron, the step's status icon and name, its count, an
overdue count when there is one, and an add button on hover or focus
(always, below lg).

An empty step is this header alone, with a count of 0 (#211). It has no
chevron, since there is nothing to open: its title is not a button, and a
spacer keeps its icon under the others'. It replaced a one-line sentence
("Ready is empty. Drop a task here..."), which read as text, not a step.

Below lg its controls answer for 44px in a 36px bar: they reach down over the
first row and not up, where the step strip has the room. The spacer keeps the
name's target and the add button's apart.

From lg up it sticks under what is pinned above it while its rows scroll:
the step line (`--line-h`) and the column heads (`--heads-h`, which the heads
take as their height too: a number written here left a 2px seam when the
heads' text changed size, #86). The background is
opaque for that reason, not as a fill. Below lg it sticks under the phone's
header and the step strip, which shows where you are but names no step (#99).

The bar was once tinted in the step's colour, then a grey band, and seven
bands striped the page. Colour is only on the 14px status icon, and the
name is semibold so a header still reads apart from a row.
