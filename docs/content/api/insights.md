# Insights

Deterministic numbers and queues computed where the data lives: the Overview
page in one call. No LLM is involved. Source: `services/insights/insights.jac`.
{ .fl-lede }

::: walker OverviewSnapshot

Everything `/overview` renders, in one call.

**Reports** one [`OverviewData`](types.md#overviewdata):

| Field | Holds |
| --- | --- |
| `counts` | [`TaskTotals`](types.md#tasktotals), the same numbers as [`TaskCounts`](tasks.md#taskcounts) |
| `logs` | [`LogTotals`](types.md#logtotals): log entries per week for the four weeks ending in `monday`'s week and per weekday of that week, read from the days' tallies |
| `attention` | The first `attention_size` open tasks that are Blocked or past due, Blocked first, then soonest due |
| `attention_total` | How many tasks need attention in all |
| `projects` | Every project node (archived included), by name |
| `review_queue` | Tasks in Review, longest waiting first, at most `attention_size` |
| `aging` | Open tasks untouched for 7 days or more, oldest first, at most `attention_size` |
| `blocked` | Blocked tasks with the reason from their latest Blocked log entry since `from_date` (or the task notes), in the attention order, at most `attention_size` |

`monday` anchors the week (this week when empty). "Today" is the server's UTC
day. The open tasks and this week's Done are the only task rows it loads.
The burn-up comes from a separate call,
[`TaskHistory`](tasks.md#taskhistory); the Throughput card's day bars are this
week's moves to Done, `done_by_day` of [`TaskCounts`](tasks.md#taskcounts).
