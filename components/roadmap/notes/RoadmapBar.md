# RoadmapBar

One task's bar across the weeks, neutral: a step's colour stays on the step's
header. The bar carries its title (R15): inside it when it fits, beside it when
not, which `fitBars` decides once the widths are known. Done is drawn at half
strength with a check before the title; a blocked task carries a grey hatch.

A late task's bar runs on to today, and only the part past its due date is
hatched red (`dueAt`, the due day's end as a share of the bar in view), so red
on the roadmap means overdue and nothing else (R1). Every bar is opaque, Done
included (its half strength is a mix with the card, not an opacity), so the
today line passes behind it. A side clipped by the window stays square; `win`
is Timeline's window.

## dueAt

Where the due date falls in the part of the bar the window shows: 0% when the
due date is before the window (the whole bar in view is late), 100% at most.
