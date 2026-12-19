# SetupPreview

The right half of setup from lg up, and the part under the form below it: a
small picture of the app that fills in from the wizard's own state, so each
answer shows what it makes. It is a picture (`role="img"`, with a label that
says the same facts in words), not a control. Only what was answered is drawn:
a name not typed yet and steps not chosen yet are quiet bars, never sample
text. Before the page knows where setup stands (`loading`) the people line is
a bar too, since "No people yet" is not known to be true then. It is not the
landing page's `ProductShot`, which draws fixed sample rows and takes no names.

The well is the query container, so the window answers the room it has: the
sidebar sits beside the board from 29rem of well, and above it in less.

## stepsOf

The steps of the template with this key, straight from `FLOW_LINE_TEMPLATES`,
so the picture and `ApplyTemplate` read one list. The page passes no key until
step 3, since the template is not an answer before then.

## previewLabel

The picture in words for a screen reader: what is named, who was added and
which steps, and what is still open.
