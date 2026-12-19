# Shortcuts

App-wide keys on app pages other than the setup wizard: ⌘K / Ctrl+K opens
the palette, ⌘/ / Ctrl+/ toggles the chat (Ctrl+J is Chrome's downloads on
Windows) and `?` opens the list of keys (#95). Renders nothing.

`?` is a key on its own, so it waits while the press lands in a field
(`typingIn`) and while a menu or a list is open, the palette's included, where
a letter picks a row. It is read from `e.key`, so it follows the keyboard's
layout. The palette's "Keyboard shortcuts" action asks for the same list with
a `flowline:keys` window event.
