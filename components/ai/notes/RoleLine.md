# RoleLine

One role in the AI page's table: its name, the steps it owns in the board's order,
and a switch for each entry of `AI_RESPONSIBILITIES`, named for the role ("Code
review for Product Engineer"), so no two controls on the page share a name (#98).

## RoleLine.flip, turn

A switch switches. Turned on where the role holds none, it makes the responsibility
with the safest setting (comments only, every step the role owns); otherwise it is a
save of the whole responsibility with `enabled` flipped. The switch shows what was
asked for until the page's settings are back, then follows them. It is not
disabled meanwhile (that would drop the keyboard's focus); a second press waits.

## respWords

How far it may go and where, in a few words. It is the text of the button under the
role's name, which opens the editor.
