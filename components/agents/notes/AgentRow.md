# AgentRow

One role's agent as a row: the role's name (a button that picks the row for
the card under the table), the steps it wakes on, the coding agent, its model,
today's runs and its switch. Today is the AI's dashed chip while a run is
working. The model is named in the interface face ("Sonnet 5.5", `modelShort`),
not as an identifier. The switch cannot turn an agent on where the server has no
sandbox host, and still turns one off; a dead switch says why in its cell's
tooltip and to a screen reader (`NO_HOST`, R5). On a phone the middle columns fold into a meta
line under the name.

The name's button truncates an inner span, not itself: `truncate` is
`overflow: hidden`, which clipped the unseen 44 px `::after` a press answers
through below lg, so the button answered for 18 px on a phone.

The switch's cell is placed in the first row only below md (`row-start-1` beside
the name); from md up `md:row-start-auto` lets it flow, or the grid places the
pinned cell first and every column shifts. The head and the rows are separate
grids, so the last track is a fixed 3rem: an `auto` one would size to "On" in the
head and to the switch in a row, and the columns would drift apart.

A switch that cannot turn on says why in its cell's tooltip and is described by
the page's own no-host notice (`#no-host`), so the reason is read once and not
drawn twice.
