# StationMark

The step's kind as a shape, so the kind never rides on colour alone: an open
circle starts work, a half-filled one does it, a diamond hands it over, a
stop sign blocks and a filled circle with a tick finishes. Drawn 26 px
across, the size of the mockup's stations, in the step's colour token; this
is the one place on the line the step colour shows (#90).

The ring is the open step's (a 1.5 px ink circle, `MARK_HALF` in
`lineplan`). It is always drawn and only takes a colour, so a hover or a
selection moves nothing.
