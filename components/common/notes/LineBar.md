# LineBar

The step line under a project's header, kept on screen by `ProjectHead`
while the page scrolls: every step with its count and load (`LineStep`), the
step in view marked, and a click that scrolls to that step's group. It finds a
group by `data-step`, so it serves any page that tags its groups (the board,
the roadmap).

## SETTLE_MS

How long the page must stand still before a jump counts as over. A click marks
its step at once, and the scroll events of the jump it starts must not move the
mark through every step on the way.

## jump

True when the step has a group on the page. A step without one (the roadmap
draws no empty step, the board can hide them) is not marked on a click.

## landed

Whether a group is where a jump leaves it: at its scroll margin, or the page is
at its end (a step near the end cannot reach the top). When a jump comes to
rest there the clicked step keeps the mark until the next scroll; anywhere else
the person scrolled away meanwhile, and the mark is read from the page.

## stepInView

The step in view is the last one whose group has reached the pinned heads. A
group's own `scroll-margin-top` is that line, so the mark, a jump's landing and
the board's pinned step header all name the same step.

The last steps often cannot reach it, because the page ends first. Past the
scroll position where the last step that can has landed, the line that decides
moves from the pinned heads to the bottom of the window as the page runs out,
so each of them is marked in turn and the last one at the end.

## keepShown

Scrolls the line sideways, never the page, so the marked step is on screen
where the line overflows (a phone, a board beside Ask).

## busiest

The largest count on the line, what a full track stands for. A loop, since
`max()` over a list is `NaN` in the browser.

## LineBar

The mark is read again on scroll and resize, when `<main>` changes size (a
group collapsed, a page of rows landed) and when the steps or their counts
change (`shape`), once per animation frame.
