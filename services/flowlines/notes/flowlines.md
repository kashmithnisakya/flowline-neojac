# flowlines

Flow line walkers: read the org's steps and their work, and seed the one flow
line. One flow line per organization: the WorkflowSteps box under the caller's
root holds the steps and the flow line's own name and template key. A walker
visits the box or the addressed step and works there; the traversal from the
caller's root is the isolation.

The line is given, not drawn (#192): `SeedWorkspace` is the only writer of
steps and arrows, and it writes only into an empty box. A workspace made
before then keeps the steps it drew, read-only.

## flow_pool

The tasks the flow line counts and lists: one project's working set (open
plus Done reached in the last `done_days`), the board's scope. An empty
`project_id` is the default project, as on the board; a foreign or
unknown id is nothing.

## landing_step

Where a task lands: its own step when that step still exists, else the
first step whose kind matches its legacy status. One rule for the board,
the counts and the per-step panel.

## transition

One stored transition. A trigger outside TRANSITION_TRIGGERS is none; the
GitHub label is the arrow's whatever its trigger (a "label" trigger waits
for it), capped at GitHub's 50 characters, and only a label can be kept.

## GetFlowLineMeta.reports

Read-only: a GET must not write, so a workspace with no box yet
reports the defaults without creating one.

## STEP_TITLES

How many titles a step carries beside its count: what a node shows at
the flow line's closest zoom.

## read_flow_line

The steps in order, each counting the tasks it holds when `with_counts`
and carrying the first STEP_TITLES titles in the panel's order. Declared
a pure read (the stamps are on a view, not a node) so the browser caches
GetFlowLine; a write anywhere invalidates it.

The one-time tally fill lives here, not in the walker: a call the
effect pass cannot classify would cost the reader its cache verdict.

Count into plain maps first, then stamp the views: mutating a
view through a dict lookup is more than the checker can follow.

The working set is loaded once for the counts; in the panel's order
(jid, then sort_order, as ListStepTasks pages it) the first titles
per landing step are the panel's first rows, with no query per step.

## GetFlowLine.project_id

The org's steps, each carrying how much work sits on it; `project_id`
narrows the count. Computed here so the placement rule (step first, then
the legacy status fallback) has one implementation for board and view.
The count is over the working set (`done_days`, as on the board), so
only that is loaded. `with_counts=False` skips the walk: the board
counts the rows it already holds, so its 60 s poll need not pay for it.

## ListStepTasks.step_id

One page of the work sitting on one step, for the panel the flow line
view opens. Placement reuses GetFlowLine's rule over the same working
set (`done_days`) so list and count never disagree; the walk touches
node fields only and the page alone is hydrated. `total` is the whole
step, so the header can keep counting.

## ListStepTasks.gather

jid first, then the real key: sorts are stable, so equal
sort_orders keep one order across pages instead of swapping.

## SeedWorkspace

Seed the org's flow line, its roles and one agent for each role that owns a
step (off, #196) from `SETUP_TEMPLATE`, atomically. Setup calls it, and so
does the flow line page of a workspace with no step.
Idempotent by refusal: with any step already present the existing flow line
is reported instead, so a double-click cannot overlay two flow lines.

## SeedWorkspace.seed

Typed locals first: the checker will not subscript a nested `any`.

Parallel lists, so templates without wording or tags keep working.

Remember which template this was. A flow line drawn before #192 never came
through here and keeps the default "".

Seed the template's roles as Role nodes, editable org data from
here on. Get-or-create by name (`role_named`), so a role the org already
made keeps whatever it says. The roles come first, because a step's owner is
written as this workspace spells the role: hand-offs compare the two exactly.
