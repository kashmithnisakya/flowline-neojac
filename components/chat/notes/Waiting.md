# Waiting

The wait for an answer is the agent's own time, which the app cannot shorten:
first a sandbox starts, then the agent works. So the line says which it is and
counts the seconds, and Stop ends the answer.

## WAIT_SHOWN_AFTER

Seconds before the count shows, so a quick answer does not flash a number.

## Waiting

The count is read off the clock on each tick, not added up, so a tab that
was in the background shows the true wait when it comes back. It is hidden
from a screen reader: the transcript is a live region, and a number that
changes every second would be read out every second.

`roomy` gives Stop the 40 px height the panel's other buttons take on a phone.
