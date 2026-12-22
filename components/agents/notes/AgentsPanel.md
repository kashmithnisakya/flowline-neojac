# AgentsPanel

The Agents view (#222): the roles on the left, and beside them the picked role's
skill file. In less than 44rem of room (a phone, or a small window with the chat
docked) it shows one of the two, and Agents above the file goes back. It answers its
own width, not the window's.

Whether the agents run is the bar's to say (`AiState`), and the list's first line says
what that means for the roles (`caption`). The page holds the agents and hands them down:
the bar counts the same rows.

## DRAFTS

An edit in hand, by agent. It is the module's, not the component's, so it is kept
while another page is open: a skill file is long to write again. A reload drops it.

## focusSoon

Puts the focus where the next thing to do is, once it is drawn: a save or a load may
draw it some frames later, so it asks a few times. One that is hidden at this width
is left alone.

## AgentsPanel.keep

One write at a time. The agents are read again before the draft goes, so the old
text is never seen in between. A refusal stays beside the text it is about.

## AgentsPanel.save

An empty file is refused here: the server would take it as Flowline's version, and
that has a menu item of its own.
