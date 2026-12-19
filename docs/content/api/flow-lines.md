# Flow lines

Read the organization's steps and the transitions between them. The board's
step groups are these steps. Flowline gives every workspace its line, so the
one walker here that writes is the seed: no walker adds, moves, rewires or
deletes a step (#192). Read [Flow lines](../concepts/flow-lines.md) first for
kinds, fallbacks and handoffs. Source: `services/flowlines/flowlines.jac`.
{ .fl-lede }

## The flow line

::: walker GetFlowLineMeta h3

**Reports** `{"name": "...", "template_key": "..."}`; with no flow line yet,
`{"name": "Flow line", "template_key": ""}`. An empty `template_key` on a line
with steps is one drawn by hand before the line was given (#192); it is shown
as it is. [`GetWorkspace`](board.md#getworkspace) carries
the same two values as `flow_name` and `template_key`.

::: walker GetFlowLine h3

**Reports** one list of [`StepView`](types.md#stepview) in `sort_order`, each with
`task_count` filled in (tasks placed by the board's fallback rules count too)
and `task_titles`, the first two titles in the step's panel order (what a node
shows at the flow line page's closest zoom). With no flow line, `[]`.

- The count is over the board's working set: open tasks plus Done tasks that
  reached Done in the last `done_days` (default 7), so the done step counts
  recent Done the way the board's Done group shows it, not the whole history. The
  titles come from the same set, so they are the first two rows
  [`ListStepTasks`](#liststeptasks) would page for that step.
- `project_id` counts only that project's tasks. A foreign id still lists the
  steps, with every count at 0 and no titles.
- `with_counts: false` skips the task walk (the board's poll uses it): every
  count is 0 and every `task_titles` empty.

::: walker ListStepTasks h3

The flow line page's step panel: the tasks sitting on one step.

**Reports** one [`TaskPage`](types.md#taskpage) ordered by `sort_order`:
`page_size` defaults to 50 and is capped at 500, and `older` is always 0. The
rows come from the same working set `GetFlowLine` counts (`done_days`), so
the panel and the node's count agree. An unknown or foreign `step_id` or
`project_id` reports an empty page.

::: walker SeedWorkspace h3

Seeds an empty flow line with the Software team line (`SETUP_TEMPLATE`, the
`jaseci` entry of `FLOW_LINE_TEMPLATES`; see
[Templates](../concepts/flow-lines.md#templates)). Setup calls it, and so does
the flow line page's "Set up the flow line" for a workspace with no steps.

**Reports** one list of [`StepView`](types.md#stepview):

| Situation | Reported | Written |
| --- | --- | --- |
| Steps already exist | The existing steps | Nothing |
| The build has no such template | `[]` | The empty box only |
| Success | The new steps, with transitions | Steps at `sort_order` 1024, 2048, ... with their entry rules; transitions with labels, carries and triggers; `template_key`; the four roles (existing names kept) |

Existing tasks are not touched; tasks with no step start landing on the new
steps through the status fallback.

## Entry rules

A step's two rules (`needs_due_date`, `needs_pr` on its
[`StepView`](types.md#stepview)) gate every move onto it: `MoveTask` and
`UpdateTask` leave the task where it is and report its view with `refused` set
(for example `"Ready needs a due date"`), `CreateTask` creates nothing, and a
GitHub trigger leaves the task and logs `Stayed on <step> · <reason>`. Tasks
already on the step stay. On the Software team line, Ready needs a due date and
In review a linked PR.

## Triggers

An arrow's `trigger` (`next_triggers` on the step it leaves) moves a task
across it without a person, from the step the arrow leaves, when the GitHub
sync or a webhook drain sees the fact. `github_label` is the arrow's GitHub
label whatever the trigger: a `label` trigger waits for it, and a repo with
label sync writes it when a task crosses the arrow. `keep_label` leaves it on
once the task moves past the step the arrow leads into (the Software team line
keeps `validated`).

| Trigger | Fires when |
| --- | --- |
| `label` | `github_label` is newly added to the task's issue or its linked PR (case-insensitive) |
| `pr_merged` | The linked PR merges |
| `changes_requested` | A review on the linked PR requests changes (webhook deliveries only) |

The move lands the task at the end of the target step's column, hands it to
the step's owner as a drag would, and logs `Moved to <step> · <why>`. A merge
that no `pr_merged` arrow takes still lands on the done step for a repo with
auto-done on.
