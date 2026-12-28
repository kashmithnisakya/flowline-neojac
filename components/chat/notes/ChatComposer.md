# ChatComposer

One box around the message, the chip and Send (#273). The message is a
`GrowText`, so a long question stays in sight: it grows to 160 px and then
scrolls. Enter sends and Shift+Enter starts a new line, which the line under
the box says and the field is described by.

The repository is a chip under the text, `+ Repository`, pressed
(`✓ Repository`) once it is added, so the box says what the message takes
along (R22 of the polish audit). It shows on a new chat only: a chat's sandbox
clones once, when it starts. Send is ink once there is something to send. The
field stays focusable while a message is on its way (read only, never
disabled), so the keyboard is not thrown out of the panel. `onSend` may be
async, so it is launched. On a phone the message is 17 px, since
Safari zooms into a field under 16.
