# ChatComposer

The repository is a chip in the composer's row, `+ Repository`, pressed
(`✓ Repository`) once it is added, so the row says what the message takes
along (R22 of the polish audit). It shows on a new chat only: a chat's sandbox
clones once, when it starts. The field stays focusable while a message is on
its way (read only, never disabled), so the keyboard is not thrown out of the
panel. `onSend` may be async, so it is launched.
