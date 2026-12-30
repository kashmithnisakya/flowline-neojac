# Types

The objects walkers report, generated from their declarations. Persisted
nodes (`Project`, `LogEntry` and the rest) are documented on the
[Data graph](../concepts/data-graph.md#nodes) page.
{ .fl-lede }

## Tasks

A list reports `TaskRow`, what the board's rows, the roadmap bars and the
step panel render; `TaskView` is a `TaskRow` plus the notes, the checklist items
and the GitHub-only fields, reported for one task by `GetTask` and by every task
write.

::: obj TaskRow h3

::: obj TaskView h3

::: obj TaskPage h3

::: obj TaskTotals h3

::: obj WeeklyHistory h3

::: obj ProjectTally h3

## Board

::: obj BoardData h3

::: obj WorkspaceView h3

::: obj GuideView h3

::: obj FilterSetView h3

## Roadmap

::: obj RoadmapData h3

## Roster

::: obj RoleView h3

::: obj RepoView h3

## Flow lines

::: obj StepView h3

## Agents' state and runs

Whether the workspace's agents have started, and their runs. `AGENT_LIMITS` caps what one
workspace's AI may do, and `RUN_NAMES` names a run's kind on the pages.

::: obj AiSettings h3

::: obj AgentRunView h3

::: obj RunLimits h3

::: obj AgentRunLine h3

::: obj AgentRunPage h3

::: obj RunEventView h3

::: obj RunEventPage h3

## AI agents

Flowline makes one agent for each role that owns a step, and it runs on Claude or
Codex (`runner`) and the workspace's own key for it. Its tools and its one duty come from
`implement` in `AGENT_DUTIES`, its model starts as `ROLE_AGENT_MODEL` and the
models it may take are `AI_PROVIDERS`' (all in `constants.jac`). It runs only on
a server with a [sandbox host](../get-started/sandbox-host.md).

::: obj AgentView h3

::: obj ProviderView h3

::: obj AiKeys h3

::: glob AGENT_LIMITS

::: glob AI_PROVIDERS

::: glob ROLE_AGENT_MODEL

::: glob RUN_NAMES

### Coding runs

`ACP_AGENTS` lists the coding agents a [coding run](../concepts/coding-runs.md)
can use, each a program that speaks the Agent Client Protocol, and `RUN_LIMITS`
what one run may take. `minutes`, `steps` and `cost_cents` are one attempt's
limits, `events` the rows it keeps (each has a knob for the gates, in
[configuration](../get-started/configuration.md)). A cost limit holds only on an
agent with a `budget_path`, where it goes in the session's settings in dollars.
`asks` says whether the agent asks a person before an edit or a command: Claude does,
Codex does not, and every page that says so reads it.
`ask_minutes` is how long a person has to answer a run's ask
(`FLOWLINE_RUN_ASK_SECONDS` sets it in seconds for the gates). `rounds` is for a
part that is not built, and nothing uses it yet.

::: glob ACP_AGENTS

::: glob RUN_LIMITS

## Activity log

::: obj LogPage h3

::: obj LogTotals h3

## Insights

::: obj OverviewData h3

::: obj BlockedItem h3

::: obj ReviewItem h3

::: obj AgingItem h3

## Chat

::: obj ChatLine h3

::: obj ChatView h3

::: obj ChatAsk h3

::: obj ChatPage h3

## GitHub

::: obj GithubConnectionView h3

::: obj GhRepoRow h3

::: obj GhIssueRow h3

::: obj GhPrRow h3

## MCP

::: obj AccessTokenView h3
