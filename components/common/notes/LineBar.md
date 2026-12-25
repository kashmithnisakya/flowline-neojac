# LineBar

The step line under a project's header, kept on screen by `ProjectHead`
while the page scrolls: every step with its count and load (`LineStep`), the
step in view marked, and a click that scrolls to that step's group. It finds a
group by `data-step`, so it serves any page that tags its groups (the board,
the roadmap).

Below lg it draws `StepStrip` instead, the same steps as one thin strip with a
menu. Both are in the page and CSS shows one, so the mark and the jump below
are one piece of code.

## HOLD_MS

A click marks its step at once, and the scroll of the jump it starts must not
move the mark through every step on the way, or off a step near the page's end
that cannot reach the top. So the clicked step keeps the mark until the person
scrolls: INPUTS are the events that say they have (a wheel, a touch, a key, a
pointer press, which covers a scrollbar), heard in the capture phase so no
component can swallow one. From then on the mark is read from the page again.

HOLD_MS ends the hold without one of them, for a scroll that sends none. It is
longer than a browser's smooth scroll, so it never ends a hold mid-jump.

## jump

True when the step has a group on the page. A step without one (the roadmap
draws no empty step, the board can hide them) is not marked on a click.

## stepInView

The step in view is the last one whose group has reached the pinned heads. A
group's own `scroll-margin-top` is that line, so the mark, a jump's landing and
the board's pinned step header all name the same step.

The last steps often cannot reach it, because the page ends first. Past the
scroll position where the last step that can has landed, the line that decides
moves from the pinned heads to the bottom of the window as the page runs out,
so each of them is marked in turn and the last one at the end.

The page counts as at its end a pixel early (`foot`), and a step that lands
there counts with the ones that cannot. Without that, a step landing exactly on
the page's last pixel left no stretch for the steps after it, and the page's
end marked it and not the last step.

## keepShown

Scrolls the line sideways, never the page, so the marked step is on screen
where the line overflows (a board beside the chat), and clear of the fade that says
the line holds more (`showItem` in `lib/strip`, #102).

## busiest

The largest count on the line, what a full track stands for. A loop, since
`max()` over a list is `NaN` in the browser.

## LineBar

The mark is read again on scroll and resize, when `<main>` changes size (a
group collapsed, a page of rows landed) and when the steps or their counts
change (`shape`).

Where the steps do not fit, the line scrolls sideways with no scrollbar:
`watchStrip` marks the sides that hold more and `.scroll-strip` fades them. It
watches again when the steps or their counts change, since it watches each
step's own size (#102).

A change of counts does not end a click's hold: the effect's cleanup leaves
`pickedRef` and its timer alone. A move's reply swaps its row in when it lands,
so counts change under a jump all the time, and the clicked step lost its mark
to it (the browser gate caught this on CI, where the replies are slow).
