# keys

One place for the app's keys (#95), so a tooltip, a key chip and the Keyboard
sheet name a key the same way. A key is written as a combo: `mod+K`, `mod+/`,
`mod+Enter`, or the key itself (`N`, `/`, `Esc`). `mod` is Command on a Mac
and Ctrl anywhere else, which is what the handlers test (`metaKey or ctrlKey`).

## KEY_ROWS

Every key the app answers, as `[group, keys, what it does]`. `keys` is one
combo or several with a space between; the words `or` and `to` are drawn as
words, the rest as chips. A handler that gains or loses a key changes its row
here: the sheet has no other list, and the browser gate presses the rows.

Not listed: Enter in a field, which sends that field, and the keys a menu, a
select or a radio group answers by being one.

## SHOWN

Enter is drawn `↵`, the way the palette's foot has always drawn it.

## modKey

`⌘` on a Mac, an iPhone or an iPad, else `Ctrl ` with its space, so
`modKey() + "K"` reads `⌘K` or `Ctrl K` (#34).

## keySpoken

The combo in words, for a screen reader: a chip's own text is hidden from it,
since `⌘`, `/` and an arrow are read badly or not at all.

## keyHint

A control's tooltip: its label, then the key in brackets.

## typingIn

Whether a key press landed in a field. A key on its own does nothing there.
`getattr` because the target can be the document, which has no tag name.
