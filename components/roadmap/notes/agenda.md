# agenda

The phone roadmap lists a task once, under the week its span ends, so a task
of five weeks is one row and not five. The words here are what a row and a
week's header say; `partsOf` decides the parts and their order.

## bothEnds

Two days as "Dec 14 to 20", the month said again only when the second is in
another one. No year, like every other date in the app.

## weekTitle

This week, next week and last week have a name. Any other week is known by its
dates alone.

## whenOf

How a span reads under its week: its end, since that is what the row is listed
by. "Until Wed" once the task is under way, both ends while it has not started,
and the date beside the weekday in any week but this one.

## partOf

One part with its rows in the order they end. A week with no name is titled by
its dates, and then shows none beside the title.

## partsOf

The parts in reading order: Past due (open and late, the oldest first), then
this week and each later week of the window, an empty one included as a line,
then Later (ends after the window) and last the weeks already over, nearest
first, only where something ended in them. `groups` are the page's step
groups, so a row keeps its step's icon, name and key. While a new window
loads, the old rows can end in a week outside it: that week is still listed.

The first row of each step is its `lead`: it carries `data-step`, which is
where the step line's menu jumps on a phone.
