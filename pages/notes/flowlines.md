# flowlines

flowline - Flow line page (/flowlines): the project's header, then one framed
diagram with a single toolbar, "Set by Flowline", Flow or Lanes. The line is
given (#192): nothing here writes a step or an arrow, and a workspace with no
steps gets one button that seeds the Software team line. Drag pans, ctrl or
cmd + wheel and pinch zoom, F fits. Phones open on an ordered step list.
The checks under the key are advisory: an older workspace keeps its own line.

Implementations for the Flow line page. Loaders and task writes reload through
GetFlowLine rather than patching local state: the walker is the only place the
prev/next truth lives. Zoom and pan go through zoomTo/applyPan, which keep a
piece of the drawing in view whatever the gesture.

## BLANK_TASK

The board's task form, so the dialog opened from the panel is the
board's dialog with the board's fields, not a second shape of task.

Step kinds whose task dialog offers the reviewer fields, as on the board.

The step sheet sits over the canvas's right side at this width (27.5rem).

How far past a frame edge a pan may carry the drawing's edge, in px.

## FlowLinePage

The org's roles and roster, for the Lane view's labels and the
task dialog's people.

Viewer projection: "flow" renders the hand-drawn positions,
"lanes" a computed swimlane layout (lane = owner role, column =
flow depth). Persisted per browser.

The project on screen, one always: lib/project's pick, shared with
the sidebar and the other pages. "" until the default is known.

The first read produced nothing: the page says so itself, with a
retry, rather than offering to seed a line over a real one.

`SeedWorkspace` is out, so the empty state's button waits.

Clicking a step opens its work.

Which step the panel is on, live, for checks after an await.

A row in that panel opens the BOARD's task dialog, driven from
here: same form dict, same walkers, so the two never drift.

Screen-px offset of the drawing's origin inside the viewport.

The canvas viewport's inner box, measured in the fit's layout
effect; the lane layout grows its bands into the spare height.

Phones: below 640px the page opens on the step list, and the
diagram is one tap away.

First task titles per step for the high-detail zoom, read off
the flow line with its counts.

Mirrors of zoom and pan for native listeners and quick repeats.

The zoom the last lane fit landed on (the bands grow for it), and
the zoom and pan of the last fit, to tell whether anyone moved since.

Fit when the visible area changes: first load, a new step count (the
seed), a view flip, a resize, or the step panel docking beside the canvas.

The frame is watched by a ResizeObserver, not only the window's resize:
Ask docking and the step panel take width from the canvas with no window
resize, and until #80 the line stayed at its old zoom with 336 px of it
out of view. Late web fonts widen the measured names, so they refit too,
unless the view was moved since the last fit.

Phone or not, from the same 640px breakpoint the layout uses.

A project picked anywhere else (the sidebar) redraws this page.

Wheel over the canvas: ctrl or cmd (and trackpad pinch) zooms around
the pointer, a plain wheel pans. Native and non-passive, so the page
does not scroll or zoom underneath.

Keys: F or 0 fits, + and - zoom, Space held turns a drag into a pan,
Esc closes the task panel. Never while typing or while a dialog owns
the keyboard; on the CAPTURE phase so Radix has not closed it yet.

Phones show the list unless the diagram was asked for.

The lane projection, the SAME plan the fit measured (box size included),
so the bands drawn are the bands fitted.

Roles the line names as owners, for the heading's summary.

The task dialog offers exactly the steps the canvas shows, left to
right, which is the order the board builds its columns in too.

The key lists only the kinds this flow line uses, in kind order.

Advisory checks. All plain BFS over the views already in hand.

The diagram fills the window below the head, toolbar and key.

## FlowLinePage.boot

The workspace lists and the flow line go out together; neither waits.

No stored pick: the server opened on the default project, so name it
(the pick's event then finds it on screen). A pick that is no longer
active is replaced, and its event reloads the line.

The project it starts on and the rows `loadShared` gives are held in
locals, and the pick is on `pickedRef` as well: state written here is
not readable again before the page is drawn.

## FlowLinePage.loadShared

Projects, roles and roster feed the filter, the lane
labels and the task dialog; the diagram loads fine without them, so a
failed read stays quiet. The flow line's name rides in the same view.
Gives the projects it read, for `boot` to check the pick against.

## FlowLinePage.reload

With a line on screen a toast is enough; with nothing, the page
shows its own failed card and retry.

## FlowLinePage.retryLoad

Everything again, projects and roster included: the first read failed
with them, and the card stays up (Reveal keeps its content) meanwhile.

## FlowLinePage.peekStep

Clicking the open step again closes the panel.

## FlowLinePage.refreshPeek

A page at a time from the server, which owns the placement rule. Quiet
on purpose: a save refetches through here without flashing skeletons.

## FlowLinePage.loadTitles

The titles a close zoom shows ride on the flow line itself, two per
step with work on it, so reaching that zoom makes no request; the
count on the node says the rest.

## FlowLinePage.revealStep

Where the sheet floats, it covers the right of the canvas; slide the
diagram just enough that the step it describes stays in view beside it.
A docked sheet covers nothing, so nothing slides.

## FlowLinePage.docksPanel

The step panel docks beside the canvas (`DOCK_W`) wherever that leaves
the canvas `DOCK_ROOM`, measured on the canvas row, not the window: Ask
takes width from the same row (#80, and the rule from #75). The canvas
refits, so the whole line stays in view and no step is covered. In less
room the panel floats over the right of the canvas at `PANEL_W`, as it
always did.

## FlowLinePage.seedLine

The empty state's one action: `SeedWorkspace` seeds the Software team
line into an empty box and reports what it finds otherwise, so a second
press (another tab got there first) only redraws. The workspace cache is
dropped first, since the seed writes roles too.

## FlowLinePage.mappedStatus

Nothing here learns what a step is: the kind maps to the legacy status
every other surface still keys on.

## FlowLinePage.openTask

A task with no step of its own landed here by kind, so the panel's
step is the honest answer for the dialog's Step select.

## FlowLinePage.replacePeekRow

A checklist write reports the task's fresh view; the panel row takes it.

## FlowLinePage.absorbDetails

The sheet's GetTask hands the open task's notes to the form.

## FlowLinePage.setTaskField

A computed key does not survive a dict-literal spread.

## FlowLinePage.saveTask

The counts on the nodes come from GetFlowLine, the panel from
ListStepTasks, so a save has to refresh both.

## FlowLinePage.lanePlan

The Lane view projection, recomputed on demand so the fit math and the
render can never disagree. The phone list draws no lanes.

## contentBounds

The diagram's footprint in canvas px: [minX, minY, maxX, maxY].

## laneTotal

Width of the lane columns at zoom z, with the text widths for its detail.

## laneWidthZoom

The largest lane zoom whose columns fit `availW`. Column width only grows
with the zoom, so a bisection finds it.

## FlowLinePage.drawnRects

What the canvas drew last render; before the first one, the plain layout.

## FlowLinePage.panRects

The node rects the canvas draws at zoom z, in pan-origin screen px, with
the text widths it measured last.

## FlowLinePage.contentBox

The drawn nodes at zoom z, in pan-origin screen px: [x0, y0, x1, y1].

## FlowLinePage.applyPan

Pan only as far as there is drawing to see. On an axis where the whole
drawing fits, it stays where the fit puts it (centred, or the lanes at
their origin); where it overflows, its far edges stop at the frame.

Label chips hang past the outer nodes; the last render measured by
how much, as the fit does.

The lanes start at the label gutter, where the fit leaves them, and
keep PAN_MARGIN past their last card so it never meets the frame.

## FlowLinePage.panAxis

One axis of applyPan: the drawing spans lo..hi before panning and the
frame v0..v1. A drawing that fits is centred, or held at the origin
when `pinned` (lanes, whose bands are their own edge, so no margin);
a larger one keeps both of its edges at or past the frame's.

## FlowLinePage.zoomTo

Below this the lane bands get shorter than a card.

The canvas point under (sx, sy) stays put. The lane label gutter is
fixed px, so it stays out of the scaling.

Lane columns widen to fit their names, so they do not scale evenly:
anchor on the step nearest the pointer instead of the origin.

## FlowLinePage.measureBox

Assigned only on a real change: the fit's layout effect is keyed on
these two, so an unconditional write would never settle. The row's width
(`rowW`) is read here too; it decides whether the step panel docks.

A new frame size moves the bounds: keep the pan inside them.

## FlowLinePage.fitZoom

Lanes: the widest zoom whose columns fit beside the label gutter,
no taller than the bands at their natural height. The bands then
grow to fill the box at exactly this zoom (lanePlan's hint).

The nodes' box is fitted with `FIT_PAD` (48 px) on every side (#80). A
label chip that hangs past the outer nodes by more than that keeps 12 px
from the frame: the overhang is roughly the same screen px at any zoom,
so the last render's is reserved.

The hand-drawn line stops at 100%, past which its nodes only grow
emptier.

A card grows past its base width to fit its badge and owner, which
the span above cannot see, so shrink until the drawn box fits.

Centre the nodes in the room the padding leaves; a drawing wider or
taller than that (a phone at the smallest zoom) starts at its first step
instead of its middle. The 4 px of give is for the last pass's remainder:
a node is as wide as its text, so the shrink never lands exactly.

The overhang at the new zoom is only known once it is drawn: fit once
more on the next frame with those margins.

## FlowLinePage.onWheel

Trackpad pinch arrives as ctrl + small deltas; a mouse wheel notch
is about 100, so both land on a sensible step.

## FlowLinePage.onKeyDown

Held Space turns any drag into a pan, even one that starts on a step.

## FlowLinePage.beginDrag

Floating controls over the canvas keep their own pointer.

A second finger: whatever the first one started becomes a pinch.

Any other press becomes a pan once it moves, and stays a click (open a
step, close the panel) if it does not.

## FlowLinePage.moveDrag

Capture only once it is really a drag, so a plain click still
reaches the step under it.

## FlowLinePage.endDrag

A pan or a pinch that moved stamps `swallowRef`: the release clicks the
element it started on, and that click must not open a step.
