# strip

A strip that scrolls sideways and hides its scrollbar gave no sign that it
held more: the step line beside the chat, the Workspace tabs on a phone (#102). The
`.scroll-strip` class in `styles/global.css` fades a side that has more and
brings the strip to rest on an item; this module says which sides those are,
since CSS cannot read a scroll position in every browser the app runs in.

## STRIP_FADE

The width of the fade, in px. `--strip-fade` in the stylesheet is the same
number: change both.

## sidesWithMore

"start", "end", "start end" or nothing. A pixel of slack, since a scroll
position is a fraction on a scaled screen and never quite reaches its end.

## markSides

Writes the sides to `data-more`, which the stylesheet reads. The attribute is
written only when it changes: this runs on every scroll event.

## watchStrip

Marks the sides now, on every scroll, and when the strip or one of its items
changes size (a window resize, the chat docking, a count that grew a digit). Gives
the function that stops watching, for an effect's cleanup. An effect that
calls this watches the items the strip has then, so it runs again when they
change.

`keep` is a selector for the item that must stay in view, the marked one. A
change of size brings it back: a phone turned on its side and back leaves
Safari's strip at its start, and the chat docking narrows the step line under the
marked step.

The strip rests on an item (`scroll-snap-type: x mandatory`), so the few
pixels a browser scrolls to show a focused item that is cut are taken back at
once, in Chromium and Safari. A keyboard's focus therefore goes through
`showItem` as well. Only a keyboard's (`:focus-visible`): a press with a
pointer focuses too, and a strip that moved under the pointer between the
press and the release would lose the click.

## showItem

Scrolls the strip, never the page, until the item is clear of both fades: it
lands in the middle, or as near to it as the strip's ends allow. An item
already clear of them is left where it is.

The scroll is smooth only where the caller asks and the reader has not asked
for less motion (`prefers-reduced-motion`): a script that asks for a smooth
scroll gets one whatever the stylesheet says.
