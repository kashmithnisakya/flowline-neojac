# AgentsPanel

The Agents view (#222): the roles on the left, and beside them the picked role's
skill file. In less than 44rem of room (a phone, or a small window with the chat
docked) it shows one of the two, and Agents above the file goes back. It answers its
own width, not the window's.

A server with no sandbox host is a solid notice with the warning hairline. That
notice, or the key's place in the bar above, is what describes a switch that
cannot turn on (`blockedBy`, R5).

## DRAFTS

An edit in hand, by agent. It is the module's, not the component's, so it is kept
while another page is open: a skill file is long to write again. A reload drops it.

## focusSoon

Puts the focus where the next thing to do is, once it is drawn: a save or a load may
draw it some frames later, so it asks a few times. One that is hidden at this width
is left alone.

## AgentsPanel.followKey

Removing the key switches every agent off on the server, so the switches are read
again when the key goes while this is open.

## AgentsPanel.keep

One write at a time. The agents are read again before the draft goes, so the old
text is never seen in between. A refusal stays beside the text it is about.

## AgentsPanel.save

An empty file is refused here: the server would take it as Flowline's version, and
that has a menu item of its own.
