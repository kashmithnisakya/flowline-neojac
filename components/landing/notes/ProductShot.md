# ProductShot

The picture of the product: the board, drawn from sample rows at a fixed
text scale and clipped by its frame. It reads no data and takes no pointer.
The layout stays fluid, so `.lp-shot-in` only picks the scale per breakpoint.

Below md it draws `PhoneShot` in its place: the whole board cannot be read at a
phone's width, whatever the scale (#85).
