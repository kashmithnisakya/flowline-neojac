# StepStrip

The step line below lg, drawn by `LineBar` in place of the named steps, which
took 40 px and showed three of seven on a phone. One 4 px track a step, filled
with its share of the busiest step (`loadShare`, as `LineStep` does), the step
in view taller and darker. It names no step: the step's own header, stuck right
under the strip, does (`StepHeader`).

The whole strip is one button that opens every step as a menu (`StepPick`). It
draws 20 px and answers for 44 (#96). The other 24 px cannot be padding: the
step's header is stuck right under it with controls of its own, and a taller
strip would cost 24 px on a screen whose pinned bars are a budget (#99). So a
press on the room under the strip that no control holds opens the menu
(`underStrip`). Where the strip has 44 px to itself, as on the roadmap and a
tablet's board (`--line-h` there is 2.75rem), it takes none of that room.

## closed

The jump starts once the menu has closed and the strip has its focus back: a
scroll started from the item itself runs while the menu still holds the page.
