# Insights

Deterministic numbers and queues computed where the data lives:
the Overview page in one call, and the workspace snapshot the assistant reads.
No LLM is involved. Source: `services/insights/insights.jac`.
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
The burn-up and throughput charts come from a separate call,
[`TaskHistory`](tasks.md#taskhistory).

::: walker Digest

**Reports** one [`Snapshot`](types.md#snapshot) for the period `from_date` to
`to_date` (both default to today): headline counts, blocked and review queues,
aging and overdue work, per-project stats, and the period's
newest 200 log entries as activity lines, oldest first. This is exactly the
object the [assistant](assistant.md) is given.

!!! info "How the snapshot counts"

    - `done_in_period` counts tasks that moved to Done on or after `from_date`
      (by `done_at`); a task created straight into Done counts nowhere, and
      an imported closed issue counts on the day GitHub closed it.
    - `log_entries_in_period` comes from the days' counts, so they cover the whole period even when `activity`
      carries only its newest 200 lines. Blocked reasons are read per
      blocked task, not from the loaded lines.
    - Project stats cover active projects and match tasks by project name.
