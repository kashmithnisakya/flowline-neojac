# EdgeChip

An arrow's label, drawn on the arrow (#80). The chip shows the arrow's name
and nothing else; what it carries and what moves a task along it are in the
card, so a label is one fact wide instead of three.

Its fill is the canvas colour, so the chip knocks out the wire it sits on.
The canvas places it (`placeChips`) and sizes it from the measured text.
It is drawn over the step nodes (one above their `z-10`, under a selected
node): in a tight spot the least bad place can touch a node's corner, and
a label whose first letter is under a node is worse than a covered corner.

Two shapes, by what the chip can do:

- **With something to add**: a button with the card. The card
  opens on hover, on keyboard focus and on a tap, and closes on leave, blur,
  Escape or a tap elsewhere. A click never closes it: under a mouse the hover
  has already opened it, and a toggle would close it in the user's face.
  Focus stays on the chip (`onOpenAutoFocus` is stopped), or the blur that
  moving focus into the card causes would close it at once.
- **With nothing to add**: a plain span that takes no pointer, so
  it is no stop for Tab and no target for a thumb.

`data-more="yes"` marks a chip with a card, for the gate.

The button carries `tabIndex={0}`: Safari's Tab skips a native button without
one (#97), and the card would be out of the keyboard's reach there.

On the line view a label is `bare`: plain words over the arrow, no box and no
fill, since nothing runs under them. Hover and focus still darken it and the
card behaves the same.
