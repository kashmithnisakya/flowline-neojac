# KeyboardSheet

The list of keys (#95): a dialog titled Keyboard that `?` opens anywhere in the
app and the palette's "Keyboard shortcuts" action opens too. It draws
`KEY_ROWS` of `lib/keys` and holds no list of its own, so it names a key the
way the tooltips and the sidebar's chips do: `⌘K` on a Mac, `Ctrl K` elsewhere.

From sm up it is two columns, Board on the right; below that one column in the
order Anywhere, Board, Flow line, Search, scrolling inside the dialog. The
phone's chrome has no entry for it: a phone has no keys to list. With a
keyboard attached `?` opens it at any width.

## KeyCap

One key as a chip at 12 px. The chip is hidden from a screen reader, which is
given the key in words instead (`keySpoken`).

## KeyGroup

A group is a section with its own heading and a description list: the key is
the term, what it does the description.

## KeyboardSheet

A dialog with no trigger gives focus to the page when it closes, so the sheet
keeps what had focus as it opened and hands focus back to it. Opened from the
palette, that was the palette's field, which is gone by then: focus goes to
the last place it was outside any dialog instead.

Focus opens on Close, the sheet's one control, as in every dialog. Moving it
to the sheet itself was tried and dropped: Safari's Tab skips a button, so
Close could not be reached there.
