# geometry

Canvas geometry shared by the lane view (FlowCanvas, lanes) and the flow
line page impl, in ONE module so the page's fit and pan and the drawing
cannot drift apart. Everything drawn is in SCREEN px (position times zoom),
so text and strokes keep their size at every zoom and only the layout
scales. The Flow view is one line with no zoom (`lineplan`); the free-form
drawing that read the saved positions went with R18.

## NODE_W

The footprint a step claims in canvas px. What is drawn inside it is
sized in screen px by the zoom's detail level, see laneRects.

Below LOW a node shows its name; up to HIGH also count and kind;
above HIGH the first task titles as well.

Node anatomy in screen px.

## nodeTitles

The first task titles a node shows at high detail, and whether "N more"
follows. Shared so the page's hit test sizes nodes as the canvas draws them.

## polySamples

Points every ~12px along a polyline [x0, y0, x1, y1, ...], so a chip can
tell when it would sit on top of another wire.

## placeChips

Put each label chip on its own wire, clear of nodes, chips and other wires
(#80). A chip is tried at each anchor along the wire first, the middle before
the ends, and its own wire costs it nothing: the chip's fill knocks the wire
out. Beside the wire costs `CHIP_BESIDE` more, so a chip only steps off when
every spot on the wire is crowded. Anchors are [x, y, |nx|, |ny|, pref] (the
wire's normal there); a chip that steps off goes up (+) or down, right (+) or
left, far enough to clear that slope. The cheapest candidate wins. Sets cx/cy.

The partner of a two-way pair is the usual reason to step off: the two wires
run 14 px apart, a chip is 20 px tall, so on its own wire it would cover the
partner as well and read as either's. It sits against the outside of its own
wire instead.

A two-way pair has the least room (its partner wire runs alongside),
so pairs choose first and everything else fits around them.

Rise over run of the wire as seen from this axis, and
the extra offset that slope forces on a chip this size.

Distance from the wire is what makes a label read as
someone else's, so every extra px costs, and a steep
lean is not worth trying at all.

Cheapest first (a stable sort keeps the preference order on ties),
so the first spot that pays nothing beyond its own cost is the best.

Crowding a node's or chip's margin costs by area. Covering its
words outright outranks everything; leaving the source lane
costs about as much as sitting 5px deep in a margin.

Across the partner wire a label reads as the partner's, and
over any other wire it hides it, so both beat a step outwards.
