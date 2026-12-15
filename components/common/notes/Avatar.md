# Avatar

Initials avatars. The fill is a hash of the name, so the same person (or
project) gets the same colour on every page; all eight fills carry white
initials at 4.5:1 or better in both themes. A manager-picked colour key maps
onto the same set. Class strings are whole literals for Tailwind's scanner.

## HUES

Initials never drop below 12px, so the two small sizes share 24px.

## hueFor

Solid fill plus white initials. A manager-picked colour key wins (unknown
keys read as slate); empty falls back to the fill hashed from the name.

## dotFor

Solid fill, for a small identity dot next to a name.

## initials

"Amara Perera" -> "AP", "Priya" -> "P".

## AvatarStack

Overlapping avatars with a "+n" tail; the full name list lives in the title.

## EmptyAvatar

Nobody assigned, where a row has a slot for people: an avatar's circle with no
fill and no initials, so the column keeps its shape and no word stands in for a
face. The ring is 3:1 against the page in both themes. Solid on purpose: a
dashed outline means AI.
