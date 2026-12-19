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

::: obj TaskTitle h3

::: obj TaskTotals h3

::: obj WeeklyHistory h3

::: obj ProjectTally h3

## Board

::: obj BoardData h3

::: obj WorkspaceView h3

::: obj FilterSetView h3

## Roadmap

::: obj RoadmapData h3

## Roster

::: obj RoleView h3

::: obj RepoView h3

## Flow lines

::: obj StepView h3

## AI switch and runs

The workspace's AI switch and its agents' runs. `AGENT_LIMITS` caps what one
workspace's AI may do, and `RUN_NAMES` names a run's kind on the pages.

::: obj AiSettings h3

::: obj AgentRunView h3

::: obj AgentRunLine h3

::: obj AgentRunPage h3

::: obj RunEventView h3

::: obj RunEventPage h3

## AI agents

Flowline makes one agent for each role that owns a step, and it runs on the
workspace's own Anthropic key. Its tools and its one duty come from
`implement` in `AGENT_DUTIES`, its model starts as `ROLE_AGENT_MODEL` and the
models it may take are `AI_PROVIDERS`' (all in `constants.jac`). It runs only on
a server with a [sandbox host](../get-started/sandbox-host.md).

::: obj AgentView h3

::: obj ProviderView h3

::: obj AiKeys h3

::: glob AGENT_LIMITS

::: glob ROLE_AGENT_MODEL

::: glob RUN_NAMES

### Coding runs

`ACP_AGENTS` lists the coding agents a [coding run](../concepts/coding-runs.md)
can use, each a program that speaks the Agent Client Protocol, and `RUN_LIMITS`
what one run may take. `ask_minutes` and `rounds` are for parts that are not
built, and nothing uses them yet.

::: glob ACP_AGENTS

::: glob RUN_LIMITS

## Activity log

::: obj LogPage h3

::: obj LogTotals h3

## Insights

::: obj OverviewData h3

::: obj Snapshot h3

::: obj BlockedItem h3

::: obj ReviewItem h3

::: obj AgingItem h3

::: obj OverdueItem h3


::: obj ProjectStat h3

::: obj ActivityLine h3

## Assistant

::: obj StandupNote h3

::: obj ProposedAction h3

::: obj AssistantReply h3

## GitHub

::: obj GithubConnectionView h3

::: obj GhRepoRow h3

::: obj GhIssueRow h3

::: obj GhPrRow h3

## MCP

::: obj AccessTokenView h3
