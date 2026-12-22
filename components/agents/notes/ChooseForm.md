# ChooseForm

One sentence at its foot says what the choice will do, and to whom, before it is made
(`willRun`), and that the chat stays on Claude (`chatNote`).

A key is asked for only when the picked maker has none or its key was refused. With the
field empty the button is `aria-disabled` and a press goes to the field: a dead button
would say nothing.

`role` is "" when the choice is for every role, which asks for no scope.

## ChooseForm.pick

Another agent takes its own default model. Going back to the one the role has takes its
model again.
