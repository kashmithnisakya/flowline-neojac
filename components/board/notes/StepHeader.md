# StepHeader

A step group's header: 36px, the page's own colour over a hairline, holding
the collapse chevron, the step's status icon and name, its count, an
overdue count when there is one, and an add button on hover or focus.

From lg up it sticks under what is pinned above it while its rows scroll:
the step line (`--line-h`) and the column heads (30px). The background is
opaque for that reason, not as a fill. Below lg it sticks under the phone's
header and the step strip, which shows where you are but names no step (#99).

The bar was once tinted in the step's colour, then a grey band, and seven
bands striped the page. Colour is only on the 14px status icon, and the
name is semibold so a header still reads apart from a row.
