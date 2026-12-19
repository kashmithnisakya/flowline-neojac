# ChatDock

The chat panel, mounted once in the root layout so a chat survives closing it.
`docked` (1280 px and up) is a right column that pushes the page, as Ask's was;
below, a sheet from the right, and from the bottom at full height on a phone.
Docked, opening focuses the composer and Escape closes only from inside the
column; the sheet does both itself.

No request waits on the agent: a message is stored, and the panel reads the
chat's events every 1.5 seconds while the agent starts or answers, and not at
all otherwise. What it has read so far is kept in `heldRef`, since a poll that
comes back reads the state as it was when it was sent.

A page opens it through `openChat` (lib/chat). A prompt with it starts a new
chat with the prompt in the composer, not sent: the palette's "Ask the chat"
does this. The header's ChatButton flips it through `flipChat` instead. The event's detail is copied to a dict
before a key is tested, since reading a key a JavaScript object lacks raises.

## ChatDock.adopt

The chat as the server last said, and its events merged with those held
(`again` replaces them, when a chat is opened).

## ChatDock.loadChat

A chat from its first event, a page at a time. A chat that is gone leaves the
panel on a new one.

## ChatDock.send

The first message makes the chat (`StartChat`, with the project this browser is
on and the repository switch); every other one is `SendChat`. A refusal is said
in a toast and the draft stays.
