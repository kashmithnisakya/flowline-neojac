# AskCard

The ask a waiting run holds (#229), drawn in the run's card whether its panel is open
or not, so nobody has to open anything to see it. It is a part of the run's dashed card
under a hairline, not a second dashed card: the run is the one piece of AI work. The
agent's options are its own, in its order; the words on them are Flowline's for each
kind, the agent's own name in the tooltip. Neither is the ink button: a person reads
the change before saying yes.

## AskCard

A choice sent shows until the next read of the run, which has it in `ask.answer` until
the bridge takes it. A refusal (late, answered, another ask since) is said under the
options and goes at the next pick. A button stays focusable while the answer is on its
way and ignores a second press (`going`).
