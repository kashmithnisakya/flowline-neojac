# StepStrip

The step line below lg, drawn by `LineBar` in place of the named steps, which
took 40 px and showed three of seven on a phone. One 4 px track a step, filled
with its share of the busiest step (`loadShare`, as `LineStep` does), the step
in view taller and darker. It names no step: the step's own header, stuck right
under the strip, does (`StepHeader`).

The whole strip is one button that opens every step as a menu (`StepPick`). It
answers 24 px tall (`.step-strip::after`). A 44 px one would cost 24 px more on
a screen whose pinned bars are a budget (#99).

## closed

The jump starts once the menu has closed and the strip has its focus back: a
scroll started from the item itself runs while the menu still holds the page.
