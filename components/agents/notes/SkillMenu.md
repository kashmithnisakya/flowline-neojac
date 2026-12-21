# SkillMenu

What else a skill file can do: read one in, download it, and go back to Flowline's
version, which is offered only while the two differ. Reading in and going back both
fill the editor and save nothing, so a person sees the text before it counts.

## SkillMenu.take

The picker is emptied after each file, or picking the same one again would say
nothing.

## SkillMenu.wroteRef

The menu's close takes the focus back to its button, so going back waits for that
before it opens the editor.
