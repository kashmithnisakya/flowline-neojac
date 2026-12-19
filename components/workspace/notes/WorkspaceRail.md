# WorkspaceRail

The workspace rail: one link per section, and the page shows the chosen one.
A sticky column at md and up, one scrolling row on a phone. Items are real
links, so a section opens in a new tab too; a plain click switches in place.
The column sticks at the offset the page already gives it (`<main>`'s top
padding: 14 px from lg, 20 px under the phone's header below it). A larger
`top` slid it down beside any section taller than the rail (#81).

## WorkspaceRail

On a phone the row scrolls sideways; keep the current section in view,
so a deep link to Preferences does not open on a clipped label.
