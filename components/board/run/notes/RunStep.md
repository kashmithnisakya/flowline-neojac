# RunStep

One line of a coding run. A step is its tool's glyph, its title on one line (a
shell command can be very long, and the whole of it is in the `title`), and a
word only when it did not simply finish.

## RunStep

A failed step is neutral, never red: this run may only read, so a refused edit
is ordinary and says so under its title. Red is for a run that failed.

## stepWord

A step its run left behind is not finished, however the run ended.
