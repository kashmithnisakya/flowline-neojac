# measure

Both drawings of the flow line, the lanes (`FlowCanvas`) and the line
(`FlowLine`), size their words from here, so a station and a card measure
the same text the same way.

## MEASURE

Measured text widths, keyed by font and text. Cleared once web fonts load.

## textWidth

Width of `text` in screen px for a CSS font shorthand. A canvas measures it;
without one a per-character estimate stands in.
