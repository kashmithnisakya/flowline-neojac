# swipeMath

How a board row answers touch below lg (R21 of the polish audit): a swipe left
slides the row over its actions (`RowSwipe`, `ACT_W` each), and a press held
`LONG_MS` without moving `SLOP` opens the step menu, as M does on a keyboard.

## slideTo

Where the row is while a finger moves it: never right of its place, and past
its actions it follows at a quarter of the finger, as iOS rubber-bands.

## restAt

Where it settles when the finger lifts: open once it is past half its actions.
