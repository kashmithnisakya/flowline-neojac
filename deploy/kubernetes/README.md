# Flowline on Kubernetes

Flowline as several pods of one Deployment, built for a neojac place that
provides everything the pods share. Nothing in the app's modules changes.
This is a test setup: it runs on a local kind cluster, and no cloud cluster
has been tried. [What the tests found](#what-the-tests-found) lists what must
be settled before it serves anyone.

## What the place provides

`jac.toml` here is the place. `neojac build flowline --place deploy/kubernetes`
builds the program with these plugins:

| Abstraction | Plugin | From | What the pods share through it |
| --- | --- | --- | --- |
| `store` | `pgstore` | neojac-postgres v0.2.1 | The graph, in the schema `flowline` |
| `auth` | `pgauth` | neojac-postgres v0.2.1 | Accounts and sessions |
| `limits` | `pglimits` | neojac-postgres v0.2.1 | The sign-in and registration limits |
| `files` | `pgfiles` | neojac-postgres v0.2.1 | Files |
| `schedule` | `kubeschedule` | neojac-kubernetes v0.1.0 | Each scheduled function's turn, held by a Lease |
| `jobs` | `kubejobs` | neojac-kubernetes v0.1.0 | Jobs, as Kubernetes Jobs (Flowline starts none) |
| `llm`, `mail`, `transport` | `openai`, `smtp`, `http` | neojac | Nothing |

The two repositories hold several packages each, so they are used by path
from checkouts. `fetch-plugins.sh` clones them into `eco/` here (ignored by
git) at pinned commits; the image build runs it.

## Files

| Path | What it is |
| --- | --- |
| `jac.toml` | The place |
| `fetch-plugins.sh` | Fetches the two plugin repositories at pinned commits |
| `Dockerfile` | Builds the program for the place on Linux and puts it in an image |
| `base/` | What any cluster needs: the service account and its rights, the Deployment, the Service |
| `local/cluster.yaml`, `local/*.yaml` | The kind cluster, a Postgres, the gates' GitHub stand-in, node ports |
| `local/up.sh`, `down.sh` | Make the cluster, build, load and deploy; delete the cluster |
| `local/gates.sh` | Run the gates against the pods |
| `local/kubectl.sh` | `kubectl` bound to the test cluster and the app's namespace |
| `tests/smoke/cluster_gate.py` | The gate for what only several pods can show |

## Run it on a local cluster

Needs docker, kind, kubectl and openssl.

```bash
deploy/kubernetes/local/up.sh              # cluster, image, deploy
deploy/kubernetes/local/gates.sh           # api, webhook, automation, agents, cluster
deploy/kubernetes/local/gates.sh cluster   # one gate by name
deploy/kubernetes/local/kubectl.sh get pods
deploy/kubernetes/local/down.sh            # delete the cluster
```

- The app is at `http://127.0.0.1:8080`, the GitHub stand-in at `http://127.0.0.1:8099`.
- The cluster has a control plane and two workers, and the two pods land on different workers.
- **The scripts never read or change the machine's own kubeconfig.** The cluster's is
  `.jac/kind/kubeconfig`, and every call names the context `kind-flowline`. Use
  `kubectl.sh` instead of `kubectl`.
- `up.sh --no-build` keeps the image and applies the manifests again.
- The browser gate is run by name, with a Python that has Playwright:
  `FLOWLINE_GATE_PYTHON=/path/to/python deploy/kubernetes/local/gates.sh browser`.
- The gates expect an empty database: run `down.sh` and `up.sh` before a full run.
- **Every step is timed.** `up.sh`, `gates.sh` and `down.sh` print how long each
  step took and add a line to `.jac/kind/timeline.log`: when it began, the
  seconds, the result and what happened. Each gate's output, with the seconds
  since it began on every line, is in `.jac/kind/gate-<name>.log`.

## What the tests showed

Run on 2026-12-04 on an Apple silicon Mac with Docker Desktop: kind 0.31.0,
Kubernetes 1.35.0 (arm64), neojac 0.5.9, two Flowline pods on two workers,
Postgres 17. The pods run as a user that is not root, on a read-only root
file system.

The gates, on a new cluster with an empty database:

| Gate | What it checks | Time | Result |
| --- | --- | --- | --- |
| API | Register, sign in, every walker, 16 calls at once | 4 s | 175 of 175 |
| Webhook | Connect, back-fill, signed deliveries, drain, isolation, the scheduled pass | 137 s | 101 of 101 |
| Automation | Entry rules, label, merge and review triggers, PR linking | 2 s | 38 of 38 |
| Agents | AI runs queued on a move, the runner, every pod killed mid review | 265 to 269 s | 75 of 75 in one run, 73 of 75 in another (finding 1) |
| Cluster | What only several pods can show, below | 74 s | 22 of 22 |
| Browser | 33 steps in Chromium | 59 s | 33 of 33 |

What the cluster gate and the watches beside it measured:

| What | Measured |
| --- | --- |
| A session made on one pod, asked for 30 times through the Service | Known 30 of 30 times |
| A task written through one pod, read on the next call | Right on 24 of 24 reads |
| 13 registrations from one address, spread over both pods | 10 accepted, the limit of one server |
| Each scheduled function, watched for 45 s | One Lease, a turn once a period, never two in one |
| The pod that holds the runner's turns is killed | Another pod takes the next turn 1.7 to 4.1 s later, no call fails |
| Every pod is replaced by a rollout, 20 calls a second meanwhile | New pods ready in 1.8 to 4.2 s, old ones gone after 8 to 10 s, 0 of 424 calls failed |
| The same rollout: the session, the tasks, the turns | All still there, the new pods hold the turns |

## What the tests found

In the order they matter.

1. **One AI review can run twice and post two reviews on a pull request.**
   With `kubeschedule` and two pods, and nothing killed:

   | Run | Reviews | Ran twice |
   | --- | --- | --- |
   | The agents gate, four runs | 18 queued a run | One review in one run (its run has `attempts = 2`) |
   | 40 reviews one after another, 8 s claim time (the gates' setting) | 40 | 1: read from GitHub twice, 2 reviews posted |
   | 30 one after another, 360 s claim time (the default) | 30 | 0, and 1 written 30 s late |
   | The same 40 with `schedule = "loop_schedule"` in this place | 40 | 0 |
   | The agents gate with `loop_schedule`, one run | 18 queued | 0: 75 of 75 checks, 229 s |

   Why:
   - A turn of the runner claims a run for `FLOWLINE_AI_LEASE_SECONDS` and hands
     the review to a thread. The answer waits in that pod's memory and is
     written at that pod's next turn (`services/agents/notes/runner.md`).
   - With `loop_schedule` every server has a turn every 5 s. `kubeschedule`
     gives each turn to one pod, and a pod that finds a turn running on
     another pod does not look again for `hold_seconds` (30 s), so the turns
     stay with one pod for 30 s or more. Watched for 15 minutes: the runner's
     turns changed pod 12 times, and one pod went 238 s without one.
   - When the claim runs out before the pod's next turn, the other pod claims
     the run, reviews it and posts again. The first answer is then dropped
     (it is an older attempt's), but its review is on the pull request.
   - With the default claim time that takes a pod 360 s without a turn, which
     was not seen (238 s at the most) and is not ruled out. What shows instead
     is a late answer: the run stays running until its pod has a turn again,
     30 s in the run above. Its pod holds the workspace's runner lease until
     then, so by the code that workspace's other queued runs wait too.

   Ways out, neither taken here:
   - `schedule = "loop_schedule"` in `jac.toml`, as `deploy/postgres` has.
     Every pod runs its own turns, and the graph leases the sync and the
     runner already take keep the pods apart. `kubeschedule` and its two
     lines then leave the place (neojac refuses a plugin that is listed and
     not used).
   - Keep `kubeschedule` and change the runner so an answer is written when
     it comes back, as the sync's thread writes its own, and does not wait
     for its pod's next turn.

2. **A pod that has just started can crash or hang under calls made at once.**
   8 callers, 150 calls each, on pods started a moment before: of 15 attempts
   10 were clean, 2 ended a pod with a segmentation fault (exit 139) and 3
   left a pod that no longer answered. Pods that had been up for a while took
   3 runs of 1200 calls with none lost. This is the neojac defect the port's
   pull request lists as its first known problem; it is not fixed here. What
   Kubernetes does about it:

   | What happened to the pod | Out of the Service | Running again | Calls lost meanwhile |
   | --- | --- | --- | --- |
   | Crashed | After 0.7 s | After 1.8 s | Those sent to it in the burst (235 of 1200) |
   | Hung, first probes (5 s and 10 s apart, 3 misses) | After 11.3 s | After 26.7 s | Half of all calls until it was out (402 of 1200 in the burst) |
   | Hung, the probes in `base/` (2 s and 5 s apart) | After about 3 s | After 16.6 s | 286 of 1200 in the burst |

3. **A rollout dropped a call until the pods waited before they ended.** The
   server ends at once on SIGTERM, while the Service can still send it a call:
   1 of 27 calls failed. With the 5 s `preStop` wait in `base/deployment.yaml`
   none failed in four rollouts (424 calls).

4. **A scheduled function can pause for 30 s after a pod is killed.** A pod
   that ends in the middle of a turn keeps the function's Lease for
   `hold_seconds` (30 by default), and no other pod takes a turn until then.
   Seen once after a forced deletion. A pod that is ending also still takes
   turns during its `preStop` wait.

5. **Behind the Service every caller has one address.** The server sees the
   node's address (`172.19.0.4` here) for all of them, so the sign-in and
   registration limits count everyone together: after 10 registrations no one
   else could register for 15 minutes. `JAC_TRANSPORT_CLIENT_HEADER` must name
   the header the gateway in front writes the caller's address into (the
   local Secret names `x-gate-client`, which the gates send). A value that is
   not an address falls back to the connection's.

6. Smaller things:
   - `/metrics` answers for the pod that took the call, so each pod is scraped on its own.
   - The app's pods start before Postgres is ready the first time, exit, and are
     started again until it is (twice each, 32 s).
   - The webhook gate waits 90 s for a scheduled pass to reach its workspace. With 7
     workspaces left by earlier runs and 2 synced per pass it did not, so the gates
     need an empty database.
   - `kind load docker-image` fails for an image of several platforms under Docker
     Desktop, so only the app's image is loaded and the nodes pull the other two.
   - Both plugin repositories declare neojac 0.5.8. They build with 0.5.9 and with 0.6.3 unchanged.
   - Flowline has no `@job`, so `kubejobs` is built in and never called.

## How long each step takes

On the machine above. "Again" is with the base images and the build caches in place.

| Step | First time | Again |
| --- | --- | --- |
| Create the cluster (three nodes) | About 90 s, 56 s of it the node image | 25 s |
| Build the image (295 MB, 70 MB compressed) | 190 s | 27 s after a source change, 61 s when the packages are installed again |
| Load the image into the three nodes | 4 s | 3 s |
| Settings and manifests | 4 s | 1 s |
| Postgres ready (its node pulls the image) | 33 to 79 s | 0 s on a cluster that has it |
| The app's two pods replaced and ready | 3 s | 2 to 4 s |
| Delete the cluster | 2 s | 2 s |

The first image build, by step: the base image 7 s, the system packages 20 s,
neojac 49 s, the two plugin repositories 3 s, `neojac install` 27 s,
`neojac build` 79 s, the runtime image 3 s.

## What a real cluster must provide

- **The image in a registry**, and its name in place of `flowline` in the Deployment.
- **The Secret `flowline-env`** in the app's namespace: `DATABASE_URL`, and what
  `.env.example` lists (`FLOWLINE_SECRETS_KEY`, the GitHub App's settings, the model key).
  `local/up.sh` shows the test values.
- **A Postgres with TLS.** The local one has none, so `up.sh` sets `JAC_STORE_TLS`,
  `JAC_AUTH_TLS`, `JAC_LIMITS_TLS` and `JAC_FILES_TLS` to `off`. Leave them unset on a
  real database: each plugin then checks the server's certificate.
- **A way in**: an Ingress or a load balancer in front of the Service (port 8000), which
  writes the caller's address into one header of its own, named by
  `JAC_TRANSPORT_CLIENT_HEADER` (finding 5).
- **The rights in `base/rbac.yaml`**, in the app's namespace and no others.
- **A decision on finding 1** before the AI runner is switched on with more than one pod.

## What was not checked

A cloud cluster, more than two pods, x86_64, an Ingress, TLS to Postgres, a
node that is lost, the Kubernetes API out of reach, a real GitHub or a real
model, and jobs (`kubejobs`).

neojac 0.6 on a cluster. The image builds with neojac 0.6.3 (2026-12-09) and
its program starts as far as asking for the Kubernetes API, but the cluster
and its gates have not been run on it: everything measured above is 0.5.9's.
