# Flow lines

Flowline sets one flow line for every workspace, the Software team line,
and `/flowlines` shows it. The board's step groups **are** those steps, so
the two views cannot disagree: they read the same nodes.
{ .fl-lede }

!!! note "Naming"

    The feature was called "workflow" until August 2026. The archetypes kept
    that name (`WorkflowStep`, `WorkflowSteps`) because moving or renaming a
    declaration orphans stored data.

## Steps and kinds

A step is a `WorkflowStep` node under the `WorkflowSteps` box. It has a name,
a colour, an owner **role** (not a person), a one-line blurb, a canvas position
and a `sort_order`. Behind the name sits a semantic **kind**:

| Kind | Means | Legacy status written | Default colour |
| --- | --- | --- | --- |
| `start` | Not started | `Backlog` | <span class="fl-step fl-step--sky">sky</span> |
| `active` | Someone is on it | `In Progress` | <span class="fl-step fl-step--indigo">indigo</span> |
| `handoff` | Waiting on another person (review) | `Review` | <span class="fl-step fl-step--amber">amber</span> |
| `blocked` | Stopped, needs attention | `Blocked` | <span class="fl-step fl-step--rose">rose</span> |
| `done` | Terminal | `Done` | <span class="fl-step fl-step--emerald">emerald</span> |

The app keys behaviour on the kind, never the name. A workspace set up before
the line was fixed keeps its own steps under its own names, and they behave
the same way.

::: glob KIND_STATUS

::: glob STATUS_KIND

## Why every move writes two fields

Roughly thirty places in the code care what a status *means*: Done is terminal,
Blocked needs attention, Review is a handoff. Rather than teach insights, the
GitHub sync and the log what a step is, **every task write sets
`step_id` and the legacy `status` mapped through `KIND_STATUS`**. Those
subsystems keep reading `status`.

```mermaid
flowchart LR
    move["MoveTask<br/>step_id = Implement"] --> step["WorkflowStep<br/>kind = active"]
    step -- "KIND_STATUS" --> status["status = In Progress"]
    status --> insights["Insights"]
    status --> github["GitHub sync"]
    status --> log["Activity log"]
```

`Changes Requested` is the one legacy status with no kind of its own; it maps
back to `active`.

### Done has a date

Every status write goes through `Task.set_status(status, stamp)`, never a plain
assignment. It stamps `done_at` when a task enters Done and clears it when the
task leaves. The done day is `done_at` (falling back to `updated_at` on rows
written before the stamp existed), and a task created straight into Done is
history rather than throughput. A closed issue from a GitHub import carries the
issue's own created and closed dates, so it counts in the week it was really
closed. The Overview's weekly counts, the burn-up charts and the board's
recent-done window all read that one rule, so they agree.

## Transitions

A step stores its outgoing transitions in its own `transitions` field, in draw
order, one entry per target:

```json
{"to": "<target step jid>", "label": "ready and tested", "carries": "pr"}
```

- `label` says what has to be true to cross.
- `carries` is `issue` (no code yet), `pr` (code, waiting on a person) or
  empty.
- Cycles and branches are allowed on purpose: In review sends work back to
  Building.
- There are no edges between steps. Incoming transitions are computed by
  reading every step's list (`StepView.prev_ids`), and a transition that
  points at a step that is gone is dropped from the view.

## Templates

One template ships in `FLOW_LINE_TEMPLATES`: Software team
(`SETUP_TEMPLATE`). `SeedWorkspace` seeds it with its four roles. Setup calls
it, and so does the flow line page when a workspace has no steps (its one
button, "Set up the flow line"). The seed writes only into an **empty** flow
line: if any step exists it reports the steps and writes nothing, so a second
call changes nothing. The template's key is stored as the box's
`template_key`.

| | Steps | Can it change? |
| --- | --- | --- |
| A new workspace | The Software team line below | No: the page shows "Set by Flowline" where Edit was |
| A workspace set up before the line was fixed | Its own steps, as it left them (Simple's four, or its own) | No: read-only, the same as above |
| A workspace with no steps | None, until the page's button seeds Software team | Only by that seed |

No walker writes a step or an arrow but the seed, so nothing in the app may
assume the seven names below: an older workspace still runs on its own. The one
exception is Flowline's own: a line Software team seeded before #276 gets its arrows'
[verdicts](#verdicts) and Final check's "polish needed" arrow back to In review once,
the first time one of its projects is set to run on its own.

### Software team (`jaseci`)

Seven steps from the GitHub issue pool to Done. Work stays an issue until an
engineer picks it up and opens a PR; from there it is a PR until the Model
Oversight Engineer marks it done. Arrows marked *auto* move work on their own
(see [Automation](#automation)).

```mermaid
flowchart TB
    U["Incoming<br/><small>start · anyone</small>"]
    V["Ready<br/><small>start · Product Engineer · needs a due date</small>"]
    P["Building<br/><small>active · Model Pilot Engineer</small>"]
    A["Design<br/><small>active · Architect</small>"]
    R["In review<br/><small>handoff · Product Engineer · needs a PR</small>"]
    M["Final check<br/><small>handoff · Model Oversight Engineer</small>"]
    D["Done<br/><small>done · Model Oversight Engineer</small>"]

    U -- "auto: label validated" --> V
    V -- "picked up" --> P
    P -- "needs a design decision" --> A
    A -- "decision made" --> P
    P -- "auto: label ready-to-review" --> R
    R -- "auto: changes requested" --> P
    R -- "auto: PR merged" --> M
    M -- "correct, no polish" --> D
    M -- "polish needed" --> R

    classDef sky stroke:#2e6c97,stroke-width:2px
    classDef indigo stroke:#5550ac,stroke-width:2px
    classDef slate stroke:#6a726e,stroke-width:2px
    classDef amber stroke:#a1711a,stroke-width:2px
    classDef rose stroke:#a34b83,stroke-width:2px
    classDef emerald stroke:#387a51,stroke-width:2px
    class U sky
    class V,R indigo
    class A slate
    class P amber
    class M rose
    class D emerald
```

Software team also seeds four roles (Product Engineer, Model Pilot Engineer,
Architect, Model Oversight Engineer) as ordinary `Role` nodes that the team
can edit afterwards. Existing roles with the same name are left alone, and
the box records `template_key = "jaseci"`.

## Automation

Three settings on the flow line itself make it act on its own. The seed sets
all three, and the flow line page shows two of them: a rule in the facts of the step's
panel, a trigger as *auto* on its arrow. The third, an arrow's verdict, is read only on
a project that [runs on its own](coding-runs.md#a-project-that-runs-on-its-own).

**Entry rules** on a step (`needs_due_date`, `needs_pr`; Ready needs a due
date and In review a PR in the Software team line) turn a task away unless it
has a due date or a linked PR.
They hold for every move onto the step: a board drag, a sheet save, a new
task and a GitHub trigger. The page stops the move before sending it and the
server refuses it too (`refused` on the reported task view).

**Triggers** on a transition (`trigger`, `github_label`) move a task across
the arrow when the GitHub sync or a webhook drain sees the fact, only from
the step the arrow leaves:

| Trigger | Fires when |
| --- | --- |
| `label` | The named label is newly added to the task's issue or its linked PR |
| `pr_merged` | The linked PR merges |
| `changes_requested` | A review on the linked PR requests changes |

A triggered move lands like a drag: the end of the target column, the step's
owner role on the log line, and the log reads `Moved to <step> · <why>`. When the target's entry rule
turns it away the task stays and the log reads `Stayed on <step> · <reason>`.
A PR is linked to its task when its body closes the issue (`Closes #12`,
`fixes org/repo#12`); see [GitHub sync](github-sync.md).

**GitHub labels** on a transition work the other way too. For a repo with
label sync on, a move across an arrow that names a label adds it on GitHub,
by hand or by a trigger (except the label that moved it), to the linked PR
when the arrow carries a PR and to the issue otherwise. Leaving a step takes
off the labels of the arrows into it unless the arrow keeps them. In the
Software team template:

| Arrow | Label | Where | Taken off when |
| --- | --- | --- | --- |
| Incoming → Ready | `validated` | issue | never (kept) |
| Building → Design | `needs-design` | issue | the task goes back to Building |
| Building → In review | `ready-to-review` | PR | the task goes back to Building, or merges |
| In review → Building | `changes-requested` | PR | the task goes back to In review |

The log line names each write (`Moved to Ready · labelled validated on
GitHub`), and a GitHub error never blocks the move.

??? example "The templates as declared in `constants.jac`"

    ::: glob FLOW_LINE_TEMPLATES

### Verdicts

An arrow can name a **verdict** (`verdict`): the word a step's agent ends its run with
to send the task along that arrow, on a project that
[runs on its own](coding-runs.md#a-project-that-runs-on-its-own) (#276). The run gives
it through [`finish_step`](../api/mcp.md#tools), and the move is the one a drag would
be: the entry rules hold, the log names the verdict, and the next step's agent is queued.
On any other project an arrow's verdict is never read. In the Software team line:

| Step | Its verdicts | The task goes to |
| --- | --- | --- |
| Ready | `valid` | Building |
| Building | `needs_design`, or its change (a pull request, no verdict) | Design, or In review |
| Design | `designed` | Building |
| In review | `approve` (Flowline merges the pull request first), `changes` | Final check, Building |
| Final check | `clean`, or its one cleanup (a pull request, no verdict) | Done, or In review ("polish needed") |
| Done | `summary` | Stays: the comment is the task's summary |
| Every step | `hold` | Stays, for a person |

Incoming → Ready names no verdict: a person, or the `validated` label, moves a task
onto Ready, and that is what starts the line.

## Where a task sits on the board

Tasks written before flow lines existed, tasks whose step was deleted, and
tasks moved by their status alone (`MoveTask` with no `step_id`, as Ask once did)
carry an empty `step_id`. Both fallbacks below are load-bearing.

1. **`step_id` names an existing step:** the task sits on that step.
2. **Otherwise:** the task sits on the first step whose kind is
   `STATUS_KIND[status]` (a Blocked task goes to the first `blocked` step).
3. **No step of that kind exists:** the flow line's counts leave the task out,
   and the board draws it in its first step group.
4. **No flow line at all:** the board falls back to the legacy `STATUSES` as
   groups, and a task's `status` is its group.

The log and the Overview name such a task by the step the board shows it on
(`Moved to Building`, a `Building` chip), never by the status behind it, so
no page names a step the line does not have (#43).

!!! info "First, by which order?"

    The server takes the first step of a kind by `sort_order`; the board
    orders its step groups by canvas `x`, then `sort_order`. They agree unless a step
    of the same kind was created later but sits further left.

## Handoffs follow roles

A step's `owner` is a role name such as `Model Pilot Engineer`, and a task's
role is the owner of the step it is on: the board names it once, in the step's
group header, and filters by it. A task has no people (#194). When `MoveTask` moves a task
**onto a different step** with an owner, the log line names the role
(`Moved to Building · Model Pilot Engineer`); a step whose owner is `anyone`
names none. Reordering a task within its own step is never a handoff.

## What can still change

The steps, the arrows and the roles are fixed:

| Change | What happens |
| --- | --- |
| A step or an arrow | Nothing can change one: no walker writes them but `SeedWorkspace`, and it writes only into an empty line. A Software team line seeded before #276 gets its verdicts and one arrow once (above). |
| A role | Nothing can change one: the four come with the line (`SeedWorkspace`), and Settings' Flow line & roles section lists them read only. |
| A task's step | Every move still goes through the entry rules and writes `step_id` and `status` together. |

The walkers are documented in the [Flow lines API](../api/flow-lines.md).
