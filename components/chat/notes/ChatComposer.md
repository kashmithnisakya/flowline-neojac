# ChatComposer

The repository switch shows on a new chat only: a chat's sandbox clones once,
when it starts. The field stays focusable while a message is on its way (read
only, never disabled), so the keyboard is not thrown out of the panel. `onSend`
may be async, so it is launched.
