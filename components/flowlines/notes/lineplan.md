# lineplan

The flow line's own drawing (R18 of the polish audit): every step on one
straight line in the board's order (columnKeys: canvas x, then sort_order),
read left to right. Nothing here reads a step's saved x and y beyond that
order, and nothing names a step: a side step is found by its arrows.

Everything is in screen px with the line at y 0 and the first station at
x 0. Text keeps its size, so a line wider than its frame scrolls sideways;
it is never scaled under 12px.

## MARK_HALF

Half a station's mark box: the selection ring's radius and its stroke. A
station's name starts this far under its centre, ring or no ring, so
selecting a step never moves its words.

Below the line: a forward arrow's label sits `LABEL_LIFT` over it. Above
it: each arc's label sits at its top, the first tier `ARC_RISE` up and each
tier over it `ARC_STEP` higher, so a label never touches another.

## sideHosts

A side step is one whose every arrow in comes from one step on the line and
whose every arrow out goes back to it (Design and Building on the seeded
line), and which neither starts nor ends work. It hangs under that step
instead of taking a place on the line. Fewer than three steps keep them all
on the line, and of two steps that only reach each other the first stays.

## arrowHead

A filled head whose tip is at the end of the wire. The stroke stops at its
base so a round cap cannot poke out past the tip.

## hookAt

The outermost point of a side step's hook, where its label sits.

## pendants

A host's side steps, in the board's order, centred under the host's words
(its foot: name, owner line and any AI chip). Two hooks per side step: one
down on the left, one back up on the right, each with its label outside it.
`left` and `right` are how far the hooks and labels reach from the host.

## linePlan

Station centres, rects (mark box, words and AI chip: the hit box the page
fits and pans to), wires and the extent with labels. `unitW` and `unitH`
are each station's measured width and its height under the centre;
`labelW` each arrow's label width by `from>to`, 0 for none.

A pitch is the widest of what sits between two stations: the forward
label with room around it, the two stations' words, and the hooks and
labels hung under either. With `room` (the frame's width less its padding)
the pitches grow up to `SPREAD_MAX` so a short line uses a wide frame.

An arrow to the next station is a straight line. Any other arrow between
stations on the line is an arc above it: a send-back (to an earlier station)
drawn soft, a forward skip drawn like the line. Arcs take tiers by span,
shortest first, each one over every arc whose span or label it overlaps.
The hooks of side steps are soft too.
