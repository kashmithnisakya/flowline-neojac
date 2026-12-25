# ChatButton

The chat's button in a page's header, its last item in the top-right corner
(#216). It toggles the chat as ⌘/ does and is pressed while the chat is open.
Below lg it is away: the tab bar's Chat tab opens the chat there.

## ChatButton

The layout owns whether the chat is open. The button asks it to flip through a
window event (`flipChat`) and hears the answer (`CHAT_STATE_EVENT`, sent by
`tellChatShown`). A button mounted while the chat is open (a page change)
reads its first state off the page: the panel is there only while open.
