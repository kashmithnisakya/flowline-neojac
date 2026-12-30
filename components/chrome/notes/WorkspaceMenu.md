# WorkspaceMenu

The account card left the sidebar's foot (R11): the workspace's name at the top
of the sidebar is this menu's trigger (`top`), and the phone header opens it
from the same tile. The email lives inside the menu, never truncated in the
chrome. Appearance is a submenu of the theme's three choices; Settings › Appearance
changes the same preference. Help and docs, Keyboard shortcuts and What's new sit
above Sign out (`HelpItems`, #291 item 7).

## WorkspaceMenu

A trigger's asChild needs one literal child: an `{if}` slot compiles to an array,
which Radix's Slot drops, and the menu never opens.

Settings and the keyboard sheet open only once the menu has closed (`onCloseAutoFocus`, then a
`setTimeout(0)`), or the menu's unmount pulls the focus out of the window.
