# lineunits

What the flow line's Flow view measures before `lineplan` lays it out, and
how each laid wire is drawn. Pure: no state, no JSX.

## AI_CHIP_H

The AI chip under a station: its 22 px and a 6 px gap. A station's words
are its name (20) and its owner line (18).

## labelOf

An arrow's label is its name alone (#80), else what it carries, else
"auto" when something moves it, so its card stays in reach. The card says
the rest (`EdgeChip`).

## lineUnits

Each station's box is the wider of its name, its owner line and its AI
chip, measured on a canvas (`measure`), so the pitches fit the real text.
Labels are keyed `from>to`, as `lineplan` keys its wires.

## wireLooks

Every wire is solid (#90: a dashed path is AI's alone). A send-back and a
side step's hooks are the soft wire colour at 1.5 px, the line ink at 2 px;
a wire into or out of the open step goes full ink.
