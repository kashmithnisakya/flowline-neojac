# Data graph

Every workspace is a graph under its account's root. Rows live
in boxes, a container edge says who owns what, and a handful of typed edges
link rows across boxes. This page is generated from `models.jac`
where it lists fields, so it cannot drift from the code.
{ .fl-lede }

## The shape of a workspace

**Containment.** Every row hangs under a box, and every box under the root.
These are plain `++>` edges from parent to child.

```mermaid
flowchart LR
    root(("root"))
    root --> projects["Projects"] --> project["Project"] --> task["Task"]
    root --> roles["Roles"] --> role["Role"] --> resp["Responsibility"]
    root --> steps["WorkflowSteps<br/><small>name, template_key</small>"] --> step["WorkflowStep"]
    root --> logs["Logs"] --> day["LogDay"] --> entry["LogEntry"]
    root --> filtersets["FilterSets<br/><small>board, board_set</small>"] --> filterset["FilterSet"]
    root --> runs["AgentRuns<br/><small>enabled</small>"] --> run["AgentRun"] --> event["RunEvent"]
    runs --> chat["ChatSession"] --> chatevent["RunEvent"]
    root --> agents["Agents"] --> agent["Agent"]
    root --> providers["AiProviders<br/><small>default_model, daily_tokens</small>"] --> provider["AiProvider"]
    root --> repo["Repo"]
    root --> conn["GithubConnection"]
    root --> org["Organization<br/><small>name</small>"]

    classDef box stroke-dasharray:4 3
    class projects,roles,steps,logs,filtersets,runs,agents,providers box
```

**Typed edges.** One edge in use links rows across boxes.

```mermaid
flowchart LR
    project["Project"] -- "HasRepo" --> repo["Repo"]
```

| Layout | Meaning |
| --- | --- |
| `root ++> Projects ++> Project ++> Task` | A task's project **is** its container. Every task has exactly one project, and moving a task to another project re-homes it. |
| `root ++> Roles ++> Role` | Org-level roles. A step names the one that owns it, and a task's role is its step's owner. |
| `Role ++> Responsibility` | An AI responsibility the role once carried, such as code review. Nothing reads or writes one since [#195](https://github.com/kashmithnisakya/flowline-neojac/issues/195); the server removes the stored ones as it starts ([below](#leaving-the-graph)). |
| `root ++> AgentRuns ++> AgentRun` | One run of an agent on a task: its status and result, what the task sheet shows. A review run from before #195 stays as history. The box also carries the workspace's AI switch, off until someone turns it on. |
| `AgentRuns ++> ChatSession ++> RunEvent` | One [chat](../api/chat.md): its messages (`asks`), how many are answered, and its session's state. Its events are a coding run's kind, plus a `turn` that ends each answer. A workspace keeps its 20 newest. |
| `AgentRun ++> RunEvent` | One thing a coding run did: a plan, a step, a message or a notice. The [run API](../api/run-api.md) writes them. Only a server with a [sandbox host](../get-started/sandbox-host.md) has [coding runs](coding-runs.md). |
| `root ++> Agents ++> Agent` | An [AI agent](../api/ai-agents.md): the role it plays, the steps it wakes on, its tools and its model. |
| `root ++> AiProviders ++> AiProvider` | A model account of the workspace's own, its key sealed. The box also carries the daily token budget and what was used of it. |
| `root ++> WorkflowSteps ++> WorkflowStep` | The flow line. The box also carries the flow line's display name and the template that seeded it. |
| `root ++> Logs ++> LogDay ++> LogEntry` | The activity log task events write, one `LogDay` per date. |
| `root ++> FilterSets ++> FilterSet` | Named sets of filters. The box also carries the board's own filters, so the board opens on them in any browser. |
| `root ++> Repo`, `root ++> GithubConnection` | Repos and the GitHub App installation hang off the root directly. |
| `root ++> Organization` | The organization's name, made by the first `SaveOrganization`. An account keeps no profile, so the name is the app's own data. |

## Design rules

### Boxes, made on first write

One box per kind sits under the root. Writers get or create it through a helper
(`projects_box(root)`, `roles_box`, `steps_box`, `logs_box`,
`filter_sets_box`, `agent_runs_box`);
reads look it up and return nothing when it is absent, so a read never writes.
Two overlapping first writes can leave two boxes of one kind, so the cross-kind
readers (`projects_of`, `roles_of`, `steps_of`,
`filter_sets_of`, the task readers)
merge every box while writers always take the first.

### The working set is a reader, the totals are tallies

The task readers name the rows a request works over with a predicate inside
the graph reference: `open_tasks`, `done_since` and `working_tasks` (the
board's open plus recently Done rows), `done_in_window` for a chart's window,
`done_before` for the "+N older" history, and the GitHub lookups by repo and
number. All-time totals are kept on write instead of counted:
`Project.task_total`, `done_total` and `seeded_done_total` (tasks created
already Done, history rather than throughput), and `Projects.categories`.
`ensure_tallies` fills them once for a project that has none yet
(`tallies_at` empty) and every counting walker calls it first. A walker that
writes a row and then needs it again keeps it in a local instead of looking
it up a second time.

### Containment is ownership

[`owned(holder, target)`](security.md#resolution-is-not-authorization) climbs
container edges, at most three hops (task, project, box; log entry, day,
box; responsibility, role, box; or event, run, box), and compares each parent
with the caller's root. Typed edges never lead
to a container, so they cannot make a foreign row look owned.

### Links that are fields, not edges

Some references are stored as jid strings on purpose:

| Field | Why not an edge |
| --- | --- |
| `Task.step_id` | Empty on tasks older than flow lines and on tasks whose step was deleted. The board falls back to `status`. |
| `Task.project_id` | The container project, kept in step with the container edge at every write so a list row needs no hop. The edge stays the truth: `owned` climbs it. |
| `Task.checklist` | The card's own `{id, text, done}` items, written only by the checklist walkers. |
| `FilterSets.board_set` | The saved set the board's filters came from, a hint for the menu. `DeleteFilterSet` clears it. |
| `WorkflowStep.transitions` | A list of `{to, label, carries}`. Cycles are allowed, so a step can point back upstream. Deleting a step strips its id from every other step's list. |
| `Task.gh_parent_repo`, `gh_parent_number` | GitHub sub-issue family. An edge would cost a traversal per row in every list. |
| `LogEntry.task_id`, `project_name` | The log is history: names are snapshotted when the entry is written. |
| `AgentRun.task_id`, `responsibility_id` | Like a log entry, a run outlives a deleted task or agent, and a task's runs are found by `task_id`. `responsibility_id` names the agent (an old review's, its responsibility). |

### Ids

Every node has a **jid**, the string the API uses as `id`, `task_id`,
`project_id` and so on. View objects carry it as `id`. A walker that reports a
raw node (a `Project` or a `LogEntry`) sends every field plus the node's id
as `__jid`. `resolve(id)` turns a jid back into a node and returns
`None`, never an exception, for an empty, malformed, unknown or foreign id.

### Under no workspace's root

Some things belong to no one workspace, because a webhook and a scheduled
pass arrive with no tenant attached. They are nodes too, in boxes under the
store's **shared root** (`root.shared`), declared in
`services/sharedindex.jac`. The rest of these pages call the first two the
`gh_installations` index and the `gh_deliveries` queue:

| Box and row | Key | Holds |
| --- | --- | --- |
| `Installations` / `Installation` | installation id | `root_jid` (the workspace that last connected it), `bound_at`, `webhook_seen_at`, `synced_at` |
| `Deliveries` / `Delivery` | GitHub delivery id | One queued webhook delivery (its payload as JSON text), its `outcome` and `applied_at`. Applied rows are purged after about a week. |
| `RepoLists` / `RepoList` | repo, kind and state | The page of open issues or pull requests the last sync stored for the GitHub section |
| `AiQueue` / `QueuedWorkspace` | workspace root and `lane` | The workspaces with AI runs queued: one row for reviews, one for coding runs |
| `Leases` / `Lease` | a name | Who holds a workspace's background pass, and until when, so two instances never run one pass at once |
| `AccessTokens` / `AccessToken` | SHA-256 digest | The workspace and the scope of a token an AI client connects with ([MCP server](../api/mcp.md)). Never the token. |
| `RunTokens` / `RunToken` | SHA-256 digest | The run, the workspace, the scope and the expiry of a token a coding run's sandbox calls back with. Made when the run starts, deleted when it ends. |

A write here is kept with the rest of the call's graph, when the call
returns. A lease is the exception: taking and releasing one commits at once.

See [GitHub sync](github-sync.md).

## Leaving the graph

A workspace tracks no people since #194 and runs no review since #195.
What held them leaves in two releases (#199), because a node or edge type
the program no longer declares stops the server from starting while rows
of it are kept:

| Release | What it does |
| --- | --- |
| This one | As the server starts, `services/retire` removes every `Member`, the `Members` box and every role's `Responsibility` from each workspace. Removing a member takes its `AssignedTo`, `By`, `OnProject` and `HasRole` edges with it. The fields `Task.assignee_ids`, `reviewer_id`, `reviewer_name`, `ai_outcome`, `ai_comments`, `ai_blocking`, `LogEntry.member_name` and `LogDay.member_counts` are gone already: a row that still holds one loads, and loses it when next written. |
| The next | Drops the declarations and the sweep. Run this release once on a server's data before that one. |

## Nodes

::: node Organization h3

::: node Project h3

::: node Task h3

::: node Member h3

::: node Role h3

::: node Responsibility h3

::: node WorkflowSteps h3

::: node WorkflowStep h3

::: node Logs h3

::: node LogDay h3

::: node LogEntry h3

::: node FilterSet h3

::: node AgentRun h3

::: node RunEvent h3

::: node ChatSession h3

::: node Agent h3

::: node AiProvider h3

::: node Repo h3

::: node GithubConnection h3

::: node Projects h3

::: node Members h3

::: node Roles h3

::: node FilterSets h3

::: node AgentRuns h3

::: node Agents h3

::: node AiProviders h3

## Typed edges

::: edges models.jac

Each edge carries no fields. A task's project and a row's box are plain
container edges, not typed ones.
