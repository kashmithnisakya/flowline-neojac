# Operations

Checking a running deployment, reading its signals, and changing it safely.
{ .fl-lede }

!!! warning "This page describes the jaclang deployment"

    flowline now builds with exojac, and this page has not been carried over.
    Its health endpoints, pod commands, worker metrics and upgrade steps are
    the earlier deployment's. An exojac build has no `/healthz/*` (ask
    `GET /__jac/auth/` whether it is up), serves `/metrics` behind basic auth
    with `GRAFANA_ADMIN_PASSWORD`, and runs the scheduled GitHub sync and the
    coding lane inside the one program
    ([The reconcile poll](../concepts/github-sync.md#the-reconcile-poll),
    [Coding runs](../concepts/coding-runs.md#where-it-runs)).

    What is verified for exojac: the app is one program, built with
    `exojac build flowline`, configured by environment
    variables ([Configuration](../get-started/configuration.md)) and run
    beside Postgres 17
    ([The database](../get-started/run-locally.md#the-database)). exojac
    has a hosting command of its own, `exojac launch`; it has not been tried
    with flowline.

## Health

| Endpoint | Use |
| --- | --- |
| `GET /healthz/live` | Liveness: the process is up |
| `GET /healthz/ready` | Readiness: the app can serve. CI waits on it before the smoke gates. |
| `GET /` with `Accept: text/html` | The app shell. A JSON 404 here means the deploy has no client bundle. |

Client routes such as `/board` return the app shell to a browser and a JSON 404
to `curl` without an HTML `Accept` header. That is expected.

## Signals

**Pods and resources.** `kubectl get pods` lists the pods and
`kubectl get events` the recent Kubernetes events; `kubectl top pods` reports
CPU and memory per pod.

**Metrics.** `[scale.monitoring]` is off in `jac.toml`: the shared cluster
the app ran on refused a deploy whose app runs its own Prometheus and Grafana.
That one switch also gates `/metrics`, so a deploy with it off serves none.
Where it is on (CI, or a cluster of your own), `/metrics` (Prometheus format,
with per-walker metrics) requires admin authentication and merges every
worker's series (before Jac 0.37.22 it answered `200` with an empty body
whenever more than one worker ran, jaseci-labs/jac#9190). `kubectl top pods`
reports CPU and memory per pod either way.

**Application logs.** The app logs to named loggers:

| Logger | What it reports |
| --- | --- |
| `flowline.github` | The scheduled sync's line per workspace, unbound installations, docs store failures, deliveries that raised, skipped issue state write-backs |
| `flowline.chat` | A line per chat session that ends, with its workspace, chat, attempt and why it ended, and a sandbox that could not be started |

**GitHub deliveries.** The App's **Advanced** tab lists every delivery with its
status, response body (`queued`, `echo`, `unknown_installation`...) and a
**Redeliver** button. GitHub never retries on its own.

## The scheduled GitHub sync

No page load calls GitHub. The reconcile poll runs on a server schedule,
`sync_connected_workspaces` in `services/github/schedule.jac`:

| Setting | Value | Where |
| --- | --- | --- |
| Interval | every 5 minutes (`SYNC_INTERVAL_SECONDS`, 300) | one worker per tick across workers and pods, through the runtime's `sched:` lease on the Postgres store |
| Per-workspace lease | `SYNC_LEASE_SECONDS`, 240 s | `sync:<root jid>` in the store's `kv_state`; a pass that finds it held skips the workspace |
| Grace after connect | one interval | a workspace bound inside the last interval is left to its GitHub page; its first pass is the next tick |
| Workspaces per tick | 20 (`FLOWLINE_SYNC_MAX_WORKSPACES`) | the ones whose pass is oldest; the rest follow on the next ticks, so every workspace comes up within `ceil(workspaces / 20)` ticks |

Each tick takes that many rows of the `gh_installations` index (installation id
to workspace root), oldest pass first, and runs one `SyncGithub(auto=True)`
pass in each workspace's own root:
drain the webhook queue, then poll unless the workspace synced inside its
cooldown (1 minute, or 15 while deliveries are flowing), then rewrite the open
issue and pull request pages the GitHub page renders. The pass is bounded (5
pages, 8 seconds); what is left carries to the next tick as `has_more`.

A row whose workspace no longer exists, or no longer holds that installation,
is dropped by the tick that finds it, along with its queued deliveries
(`installation 1234 unbound: the workspace no longer holds it`). The delete
names the root it read, so a workspace that took the installation over in the
meantime keeps its row. An invalid connection (a suspended or revoked
installation) keeps its row, so an `unsuspend` delivery still reaches it.

The log carries one `flowline.github` line per workspace visited
(`github sync: installation 1234: drained 0, added 1, ... lists 2`) and one
warning per failure. **Sync now** and **Re-sync history** (in the connection's ••• menu) in Settings › GitHub still
run the walker by hand, ignore the cooldown, and hold the workspace's lease for
`SYNC_LEASE_SECONDS`, so the schedule stays out of a workspace someone is
syncing. `FLOWLINE_SYNC_INTERVAL_SECONDS` in the pod environment overrides the
interval (the CI serve job sets 30 to observe a pass) and
`FLOWLINE_SYNC_MAX_WORKSPACES` the workspaces one tick takes (the CI serve job
sets 2, below the workspaces its gate binds, so a tick really caps); a
deployment leaves both unset.

## AI runs

The coding lane (`services/agents/coding.jac`) is a scheduled function, like
the GitHub sync: every 5 seconds it settles, claims and starts
[coding runs](../concepts/coding-runs.md), each in a sandbox. Flowline's own
pull request reviews, their runner and the review service were removed in
[#195](https://github.com/kashmithnisakya/flowline-neojac/issues/195).

| Signal | Where |
| --- | --- |
| One line per settled run | `flowline.agents`: `coding run workspace=… run=… attempt=… outcome=done\|failed\|skipped\|cancelled tokens=… cost_usd=…`. No repository content is ever logged. |
| `flowline_ai_runs_total{key, outcome}` | Runs settled, by outcome. |
| `flowline_ai_run_seconds{key}` | Time one run took, from its claim to its end, a histogram. |
| `flowline_ai_tokens_total{direction}` | Model tokens, `in` and `out`. |
| `flowline_ai_cost_usd_total{workspace}` | Model cost per workspace. |

The `flowline_ai_*` series sit on the app's `/metrics`, which answers only while
`GRAFANA_ADMIN_PASSWORD` is set.

**Kill switch.** Set `FLOWLINE_AGENTS_PAUSED=1` in the program's environment and
start it again: the coding lane claims nothing, moves keep queuing, and every
queued run waits until the variable is removed. To stop new runs for one
workspace, its owner presses Pause all agents on the Agents page: queued runs wait and
a run already going finishes. Removing the key on that page's Settings tab stops them
too, and cancels what runs.

## Changing a running deployment

| Change | How |
| --- | --- |
| An environment variable | Change it in the cluster's Secret, then restart the pods: a pod reads its environment once, at start |
| Code | Merge to the environment's branch, then deploy from it (`jac scale deploy main.jac`) |
| Roll back | Deploy the earlier commit again (a redeploy of an earlier version, not an instant traffic switch) |
| Restart pods | `kubectl rollout restart deployment <name>` |

A deploy restarts pods and reseeds the bundle. During the rollout the old
pods keep answering some requests for a few minutes, so check a new build with
a cache-busting query string.

## Upgrading Jac on a live deployment

Persisted anchors embed each archetype's module path, and the runtime reads
them through its own class registry. Treat a pin bump as a data migration:

1. Bump `jac-version` on a branch, reformat with the new binary, and get CI
   green (the serve job boots the new runtime against a fresh store).
2. Deploy to **dev** and exercise it with real walker calls (list tasks, move a
   card, drain GitHub). A page returning `200` proves nothing: a store written
   by a different build can let login succeed while every walker fails with
   `unregistered class Root`.
3. Only then deploy production, and keep the earlier commit ready to deploy
   again.

## Troubleshooting

| Symptom | Look at |
| --- | --- |
| The GitHub page shows a reconnect banner | A GitHub call returned 401 or 404 and marked the connection invalid. Reconnect from that banner. |
| GitHub changes stopped arriving | The delivery log: `401` (secret mismatch), `415` (content type), `unknown_installation` (reconnect the workspace), or no deliveries at all (webhook URL). |
| The chat stays on "Starting the agent" | `flowline.chat` in the logs, and [Run a sandbox host](../get-started/sandbox-host.md#look-after-it). |
| `500` `EXECUTION_ERROR` from a walker | An uncaught exception, with its traceback in the server log; usually a name missing from an import. `jac check` does not catch those, so reproduce with the API gate locally. |
| High replica count with low traffic | Memory requests versus idle usage (`kubectl top pods`). |
| `503 transport_error` | A call outlasting the gateway's forward timeout. |
