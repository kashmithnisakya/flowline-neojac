# TravelLog

Travel: one task's log entries, newest first, each a dot, a sentence and when
it happened (R14 of the polish audit). Fetched from its creation day to today;
a fresh `refreshKey` (the task's updated_at) fetches again after a move.
Renders nothing until there is something to show.

## DAY_SHORT

Without a creation day the history reaches back this far.

## clockOf

The time of day in this browser's own form: "1:54 AM" in the US, "01:54"
where the clock runs to 24.

## stampOf

"Today, 1:54 AM", "Yesterday, 4:20 PM", "Mon, 9:30 AM" within the week,
"Sep 9, 9:30 AM" before it, "Sep 9, 2025" in another year, "Sep 9" with no
time.

## exactOf

The tooltip: the whole date and the time to the second, in this browser's
words.

## TravelLog

A day of slack each side: the server stamps log days on its own
clock, which can sit a date away from this browser's.
