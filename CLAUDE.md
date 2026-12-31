# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

`AGENTS.md` covers the exojac CLI basics (`exojac docs`, `exojac check`,
`exojac browse`). This file covers what is specific to *this* app. **Read
`exojac docs <page>` before writing `.jac`**: the syntax looks like Python/JSX
but is neither, and exojac is a clean break from jaclang (the release the app
was written for until December 2026).

## Commands

```bash
exojac install                      # the PyPI and npm packages and the Postgres store plugin jac.toml lists
exojac check flowline               # check the whole app: the server space and the site
exojac check bridge && exojac test bridge       # the second program, which runs inside a sandbox
exojac fmt --fix .                  # format and apply the fixes; CI runs `exojac fmt --check .`
exojac run flowline                 # build and serve at 127.0.0.1:8000 (needs DATABASE_URL; accounts in .jac/data/flowline)
exojac dev flowline                 # the same, rebuilding and restarting as you edit
exojac build flowline               # dist/flowline-<os>-<arch>/: flowline (the pages are inside it), lib, libneojac-python.*
JAC_FLOWLINE_LISTEN=127.0.0.1:8000 JAC_FLOWLINE_DATA=$PWD/.gate-data \
    dist/flowline-*/flowline        # serve the built program: the pages and the API on one origin
exojac docs <page> | exojac docs search <text>  # the manual, and what defines a word or a diagnostic
```

Verification is a **hand-written gate suite** (`tests/smoke/`: seven API gates
and a Playwright browser gate) plus **browser QA** (see Verification below).
Only the `bridge` app has `test` blocks (`bridge/test/`). Flowline has none on
purpose: on neojac 0.6.13 to 0.6.15 testing a module that reads `models` leaves
records in the machine's cache that crash every later `exojac build flowline`
("is read where it is not held", jaseci-labs/neojac#310). `bridge` shares no
module with Flowline, so its tests are safe.

### Running with credentials

Nothing reads `.env` for the server: it reads the process environment, so
export the file first.

```bash
set -a; . ./.env; set +a
exojac build flowline && JAC_FLOWLINE_LISTEN=127.0.0.1:8000 dist/flowline-*/flowline
```

`.env` (gitignored) holds the GitHub App's settings, `FLOWLINE_SECRETS_KEY`
and the rest of what `.env.example` lists. The address is
`JAC_FLOWLINE_LISTEN` (default `127.0.0.1:8000`) and the data directory
`JAC_FLOWLINE_DATA`. Every build keeps its graph in Postgres and does not
start without `DATABASE_URL` (see "The store" below).

### Server hygiene: do this before every restart

One program serves everything, so a restart is: stop the old process, start
the new one, and read the startup line for the address. A build does not
restart a running program, and a program left running keeps its port:

```bash
lsof -ti tcp:8000 -sTCP:LISTEN | xargs kill 2>/dev/null
```

## What the move to exojac changed

The sections below this one were written while the app ran on jaclang. What
they say about the product and its data (the flow line, the board, tallies,
tenant isolation, GitHub sync, the design system) still holds. What they say
about the runtime is replaced by this list wherever the two disagree:

- **Layout.** `archwire.jac` holds every import between the project's own
  modules as a wire (`provider ++> consumer { names }`) and the spaces:
  `api` (native: `models`, `services.*`) and `site` (browser:
  `main`, `pages.*`, `components.*`, `lib.*`), joined by `app flowline`, and
  `sandbox` (native: `bridge.*`), which is `app bridge`, a program of its own. Its
  `graph layers` puts every module in one of four layers, each with a
  docstring: `shared` (`models`, `constants`), `api` (`services.*`),
  `site` (`pages.*`, `components.*`, `lib.*`) and `sandbox`
  (`bridge.*`, wired to no other layer), with `main` beside them (`api` and
  `site` nest smaller layers, E2380); the edge
  rules `Shared` and `Api` say `shared` feeds `api` and `site`, and `api`
  feeds `site`, so a wire the other way is E2099. A
  source has no `import` of a project module and no comment, and one
  docstring: the one its file opens with, which says what the module owns in
  a first paragraph of 120 characters at most (E2377, E2373). A new module
  needs one, `components/ui` included.
  Every body sits in `impl/<module>.impl.jac` and every explanation in
  `notes/<module>.md` beside it (`[fmt] notes = true`). There are no
  placement pins and no `main.jac` import list; `main.jac` is the site's
  entry only. Never set `human_mode` or `kind = "fixtures"` in `jac.toml`.
- **Endpoints.** A walker tagged `:prot` (jaclang's `:protect`) is served at
  `POST /__jac/spawn/api/<dotted.module>/<Walker>` with `{"fields": {...}}`
  and answers `{"ok": true, "data": {"fields": {...}, "reports": [...]}}`;
  the reports are at `data.fields.reports` when the walker declares a
  `reports` field, else at `data.reports`. A walker whose reports are
  undeclared reports JSON values only, so views inside its replies are
  encoded. In the browser such a view is a dict: make the object with
  `decode[T]` of `stdjac` before reading a field of it or handing it to a
  parameter typed for the view, or it is refused (`expected FilterSetView,
  found dict`; a saved filter set until 2026-12-15 and a created agent until
  2026-12-17 said they could not save for this). Accounts
  are `/__jac/auth/register`, `/__jac/auth/login` and
  `/__jac/auth/me`; there is no `/walker/` and no `/user/me`.
- **Accounts and the organization.** Sign-up registers a generated user name
  (`usernameFor` in `lib/auth`: a user name is never an email address) with
  the person's email and password, and people sign in with the email. The
  account service keeps no profile and names an account by its user name, so
  the email in the chrome is this browser's remembered copy. The
  organization's name is an `Organization` node (`GetOrganization`,
  `SaveOrganization`); `lib/session` still hands pages the old profile shape.
  Google and GitHub sign-in are the account service's own: it offers
  GitHub where the server runs with `SSO_GITHUB_CLIENT_ID` and
  `SSO_GITHUB_CLIENT_SECRET`, and Google with `SSO_GOOGLE_CLIENT_ID`,
  `SSO_GOOGLE_CLIENT_SECRET` and `JAC_AUTH_ORIGIN`; the callback is
  `<origin>/__jac/auth/<github|google>`, and there is no `/auth/callback`
  page. `components/auth/SsoButtons` draws a button for each way offered.
  An account made that way is its own account, never joined to an email
  one with the same address.
- **No effects table and no runtime walker cache.** Nothing caches a walker
  call for the browser, so `@effects`, `endpointEffects` and the stand-in
  module are gone. `lib/workspace.jac`'s own 60 s cache remains, and the rule
  that a roster write calls `forgetWorkspace()` before its refetch stands.
- **Queries.** The store has no query language: a graph reference loads what
  it names and filters in memory. Task history (`services/tasks/history`)
  filters in memory; the tallies still answer the totals.
- **The shared document store** (`gh_installations`, `gh_deliveries`,
  `gh_repo_lists`, `ai_queue`, the leases) is nodes under `root.shared`
  (`services/sharedindex`).
- **The webhook** is a `@restspec` route that checks GitHub's signature
  itself (`services/github/events`).
- **Background work** (the GitHub sync, the coding lane, the chat lane) is
  `@schedule` functions. A scheduled function runs on the thread that accepts requests,
  so a tick only claims or writes and hands waiting work (GitHub, a model)
  to a thread of its own. One process: there are no worker counts.
- **Flowline reviews no pull request itself** (#195): AI responsibilities,
  review agents, the review runner and `review/` are gone, and only coding
  runs run. Ask is gone too (#197): nothing calls `by llm()`, `jac.toml` has no
  `[llm]`, and every model call is in a sandbox, a coding run's or the chat's.
- **`/metrics`** is served by the server behind basic auth with
  `GRAFANA_ADMIN_PASSWORD`, and is not found while that is unset.
- **Pages** are flat under `pages/` (no route groups); `pages/layout.jac`
  guards the signed-in ones.
- **The release.** The sources are written for exojac 0.8.8
  (`[project] exojac`, `EXOJAC_VERSION` in both workflows, which also set
  `EXOJAC_TELEMETRY=off`). exojac is neojac renamed at 0.8.5 (27 December
  2026); the app moved from neojac 0.6.13 on 2026-12-29, and a neojac release
  no longer builds it. Since 0.8 a level of `graph layers` holds 10 boxes at
  most (E2380), so `api` and `site` nest layers of their own, and each line of
  a module's, layer's or edge rule's docstring stays within 88 columns
  (W3058; `exojac fmt --fix` wraps it).
- **What a thread may reach (E1308).** A function a `threading.Thread` runs,
  and all it calls, may not read a mutable module global (a dict or list
  `glob`, `imm` too), a logger kept in a glob, or a module that embeds CPython
  (`jwt`, `requests`). So the tables a lane or the sync reads are `comptime`
  (`RUN_LIMITS`, `KIND_STATUS`, `AI_PROVIDERS`, `ACP_AGENTS`, `MERGE_ORDER` and
  the rest), and a new one must be too; what a tick and its threads share is a
  `threading.Shared` holder read inside `with` (`STARTS`, `CHAT_STARTS`,
  `PULLS`, `POSTS`, `APP_JWT`), and a cache a `ConcurrentDict` (`TOKEN_CACHE`,
  `BOT_IDS`, the fake host's `children`); a module's logger is `log()`, and
  GitHub is called through `http_call` (native `urllib`, no `requests`). The
  App JWT is signed on the loop thread by `keep_app_jwt` (a `@schedule` every
  minute, first as the server starts) and read everywhere else with
  `held_jwt()`. The GitHub sync runs whole on its own thread: the store serves
  one thread at a time, so its graph work is allowed there.
- **A nested dict or list given to a typed local is a copy** in an exojac
  build (`inner: dict[str, any] = made["a"]`): a write to `inner` leaves
  `made` as it was. An untyped local (`inner = made["a"]`) is the same object.
  `with_budget` walked down typed locals, which neojac 0.6.13's build kept and
  0.8.8's does not (no run was told its cost limit), so it now builds each
  level and returns it. Write nested data that way, never through an alias.
- **The store.** The root `jac.toml` names the Postgres store plugin
  (`[packages] pgstore`, `[store] plugin = "pgstore"`,
  schema `flowline`), so the choice holds for every build: there is no SQLite
  build and no `deploy/postgres` place (removed 2026-12-14). The plugin needs
  Postgres 17 or newer, a user that signs in with a password (SCRAM-SHA-256)
  and `DATABASE_URL`; `JAC_STORE_TLS=off` is for a local server without TLS.
  Only the graph is there: accounts stay in `accounts.db` in the data
  directory. `[packages] pgstore` names the upstream release v0.4.0, the first
  that builds on exojac 0.8.8 (a thread that may not reach its caller's lists,
  E1308; MusabMahmoodh/neojac-postgres#10). From 2026-12-29 to 2026-12-31 it
  named a commit on the fork `kashmithnisakya/neojac-postgres` that carried
  that fix before a release did. v0.3.0 needed neojac 0.6.9 or newer. v0.2.2
  did not build on 0.6.12 or newer, so the store was switched off for a day in
  December 2026 (PR #104) and the graph was `graph.db` in the data directory:
  nothing reads a `graph.db` left from then.
- **Deploys.** There is no place in the repo: a deployment is the one
  program beside a Postgres. The Kubernetes place for several pods
  (`deploy/kubernetes`, with `pgauth`, `pglimits`, `pgfiles`, `kubejobs` and
  `kubeschedule`) was removed on 2026-12-14 with its cluster gate, since it
  could not build once the root named `pgstore` (E2220: the place took the
  plugins from a checkout by path, the root from git, and a program holds
  one copy of a package); it is in the history before that date. The
  Kubernetes sizing in "Deploy sizing" below describes the jaclang
  deployment and has not been carried over. Since 2026-12-25 a published
  release pushes two amd64 images to Docker Hub (the `images` job of
  `release.yml`, with the variable `DOCKERHUB_USERNAME` and the secret
  `DOCKERHUB_TOKEN`): `kashmithnisakya/flowline` from `docker/server.Dockerfile`
  and `kashmithnisakya/flowline-bridge` from `bridge/Dockerfile`. The server
  image is made from the build job's Linux archive, since exojac does not
  build a program that uses Python for another system (E5090).
  `k8s/` holds kustomize manifests for that image: one pod (`Recreate`, the
  accounts on a claim), an optional Postgres component, and an example overlay
  whose Secrets come from gitignored `*.env` files. No sandbox runs in a pod.

### Client rules that differ from React habits (and from jaclang)

- **State read after a write in the same handler is the value last shown.**
  (The Agents page said "No Anthropic key yet" beside a saved key while #222 was built.)
  This includes a callee and anything after an `await` in the same handler.
  Pass what was just chosen as an argument or keep it in a local; use a `Ref`
  for a value another handler needs in the same tick (`pickedRef` on the
  board and the flow line page). The "`has` state is a live cell" entry in
  the gotchas below is jaclang's and is the opposite of this.
- **Calling an `async def` only makes a coroutine.** Nothing runs until it is
  awaited, and a browser space has no `asyncio`. `lib/run` is how the client
  starts work: `launch(save())` runs one without waiting, `together([a(),
  b()])` runs several and gives their results in order (each a `Kept`, read
  `.value`), `shared(load())` is one load several callers await.
- **A handler prop may be async.** Called as a statement its coroutine is
  dropped silently, so a component calls one as `launch(onSave())`, or hands
  it on as a value lambda (`lambda { onPick(id) }`, no `;`).
- **A coroutine can be awaited once**, and a dict that settles through a
  JavaScript promise comes back a plain object: hence `shared` and `Kept`.
- **A missing dict key raises in the browser** (`d["k"]` on a dict without
  `k`), so `d["k"] or x` is no fallback: test with `"k" in d`, or read it with
  `d.get("k", x)`. No agent's canvas drew from the port until 2026-12-17 for
  this.
- **What JavaScript hands over is JavaScript's object, not a dict.** Held as
  `any`, reading a property it lacks raises (`e.detail.question` on a detail
  without one) and `in` raises too. Take it as `dict[str, any]`, which copies
  it, then test with `in` (the chat's `flowline:chat` listener; the Overview's
  standup button did nothing from the port until 2026-12-15 for this). Read a
  property of `window` or `navigator` that some browser lacks with
  `getattr(w, "name", None)`: `w.SpeechRecognition or w.webkitSpeechRecognition`
  raised in Safari, which has only the second, and no page with Ask (gone since
  #197) on it drew there until 2026-12-16. A class read off `window` is a plain function
  with no static methods: `w.URL.createObjectURL` raised, the bare `URL` works (#222).
- **`is None` is JavaScript's `=== undefined`, and the DOM answers `null`.**
  `document.querySelector(...) is not None` is true when nothing matched, so
  test a DOM lookup with `bool(...)`. The header's Chat button read as pressed
  with the chat closed until #216 for this.
- **A node held in the browser has no `id` field.** `cachedProjects()` and a
  walker's `Project` rows are node objects: read the id with `jid(p)`. `p.id`
  raised in the chat's sheet below 1280 px and the layout took the board's rows
  with it (#197). A view (`TaskRow`, `ChatView`) has an `id` of its own.
- **A React event is not the DOM's.** `isComposing` is on `e.nativeEvent`, not on
  the event a handler prop gets, and reading it off the event raised: Enter did
  nothing in the new task dialog's and the sheet's titles until #197. Read it as
  `getattr(e.nativeEvent, "isComposing", False)`.
- **A lambda that gives a value has no `;` after its one expression.**
  `lambda (p: Project) { p.name.lower() }` gives the name. With the `;` the
  body is a statement and the lambda gives `None`, and `exojac check` passes a
  call written that way. As a sort key it raises on the second row (`'<' not
  supported between instances of 'NoneType'`), so a list of one hides it:
  `defaultProject` failed every workspace with two projects until 2026-12-15.
- **Tailwind scans the sources named by the `@source` lines** at the top of
  `styles/global.css`; a new top-level folder of pages or components needs
  a line there or its classes are dropped from the bundle.
- **An `impl` of an ability restates its event** (`impl W.answer with Root
  entry { ... }`).

## Architecture

Multi-tenant flow line and task tracker. **The account is the organization**:
its name is the `Organization` node under the account's root
(`GetOrganization`, `SaveOrganization` in `services/workspace`), which
setup writes. The app asks for no personal name and tracks no people
(#194): a task's role is the owner of the step it is on.

### Server

- **`models.jac`**: every `node`/`edge`/`obj` archetype **and nothing else**.
  Archetype identity includes the module path, so **moving a declaration
  orphans persisted data**. It must also stay free of Python imports (see
  gotchas). The graph is boxed: `root ++> Projects ++> Project ++> Task`,
  `root ++> Roles ++> Role` and
  `root ++> WorkflowSteps ++> WorkflowStep` (that box also carries the flow
  line's name and template key) and `root ++> Logs ++> LogDay ++> LogEntry`
  (an entry hangs under its day; `days_between(root, since, until)` reads
  the days in a date range, filtered in the store's query) and
  `root ++> FilterSets ++> FilterSet` (named filter sets;
  the box also holds the board's own filters) and
  `root ++> AgentRuns ++> AgentRun`
  (one run of an agent on a task, naming both by jid; readers
  `runs_of_task`, `run_by_key`), and under a run its
  `RunEvent` rows (`events_of`, read by `ListRunEvents`; a rewritten row takes
  the run's newest `seq` and keeps its `first_seq`; `store_events` is the only writer); `Repo` and
  `GithubConnection` hang off the root directly.
  The one typed edge in use is `HasRepo`. A name finds its role through
  `role_named` in `services/util.jac`, in any case; only `SeedWorkspace`
  makes a role (#193). **A node or edge type leaves in two releases** (#199):
  the server does not start while rows of a type it no longer declares are
  kept, so one release removes the rows as it starts and the next drops the
  type. A field goes in one: a row that still holds it loads, and loses it
  when next written. The people (`Members`, `Member`, `AssignedTo`, `By`,
  `OnProject`, `HasRole`) and `Responsibility` left this way
  (`services/retire`, in the history).
  There is no edge between steps: a step keeps its outgoing transitions in
  its own `transitions` field (`{to, label, carries, trigger, github_label,
  keep_label}`; arrows saved before Sep 27 2026 said `trigger_label`, and
  `ensure_arrows` in `services/util.jac` renames it once per workspace,
  stamped `WorkflowSteps.arrows_at`, so a new reader of an arrow's label
  calls it first), and `step_view(s, steps)` reads incoming ids off the
  whole flow line and drops a transition to a step that is gone. **A task's project is its
  container** (no project edge), so every task has exactly one project and `CreateTask` refuses to create
  without an owned, active one; `AddRepo` needs a project for the same
  reason (the sync files issues under the repo's project). A box is made
  on first write by its get-or-create helper (`projects_box(root)` and
  friends); the cross-kind readers `projects_of`, `roles_of` and `steps_of`
  serve the walkers that aggregate from the root, and the task readers
  below serve every task walker.
- **`services/`**: the API, one folder per section (`projects`, `roster`,
  `tasks`, `board`, `log`, `flowlines`, `insights` (the Overview's
  `OverviewSnapshot`, nothing else),
  `roadmap` (`RoadmapSnapshot`, one project's dated tasks; asked for no window it
  fits one to the open work, `fit_window`, which is how the page opens, and
  `outside` counts the open dated tasks a window leaves out), `agents` (whether the
  workspace's agents were started, `AgentRuns.enabled`, read by
  `GetAiSettings`, and a task's runs, `ListRuns` never cached; `runs.jac`
  queues the agent of each role on the step from `landing_tail` (`queue_agents`), so
  every kind of move queues (a task made or imported on the step does not), and notes the workspace in the `ai_queue`
  docs-store index; `coding.jac` runs them (see AI agents below) and, once per
  workspace, cancels a review run left open from before #195
  (`retire_reviews`, "Reviews no longer run."); `RetryRun` refuses an old
  review; `FLOWLINE_AGENTS_PAUSED=1` stops the coding lane claiming, and
  `PauseAgents` (`AgentRuns.paused`, the Agents page's Pause all agents) for one
  workspace, whose queued runs wait and whose chat goes on;
  `Task.ai_state` (queued, coding, or waiting while a run waits on a person; the
  row's AI chip) is kept by `settle_ai` at every write point that moves a run
  (queue, claim, settle, the run API's sync, `RetryRun`, `CancelRun`), so a new one
  must call it too;
  `ListAgentRuns` pages the workspace's runs for the Agents page, and
  `WorkspaceView.ai_open` is how many are open, for the sidebar;
  `metrics.jac` counts runs with plain `prometheus_client` counters on
  `/metrics`),
  `filters` (the
  saved-filter writers),
  `workspace` (`GetWorkspace`: the roster, projects, flow line, repos,
  roles, saved filter sets, flow line meta and GitHub
  connection in one read;
  `BoardSnapshot` fills its workspace fields from the same
  `workspace_view` helper, so there is one definition of those lists), and
  `github` with `github.jac`, `events.jac`, `schedule.jac` (the scheduled
  sync, a function, not a walker) and `util.jac`) plus
  `services/util.jac` for shared server-only helpers. Every endpoint walker
  is **`walker:prot`** (a signed-in caller only); there are no `:pub`
  walkers, and a plain `walker` or `def` is not served. The `find_*` lookup
  bases and the scheduled functions stay plain on purpose. Ability bodies sit
  in the module's impl annex, like every other body.
  **A box-scoped walker visits, it does not read from the root.** Its
  `Root entry` ability only decides where to go: `visit [here-->[?:Roles]]
  else { report []; }` for a read (a GET never makes a box), `visit
  projects_box(here)` for a write, `visit [target]` after `resolve` +
  `owned` for a jid-addressed row (the `find_task` / `find_step` /
  `find_project` lookup bases). The work happens in a
  `with <Box> entry` or `with <Row> entry` ability, where the traversal from
  the caller's root is the isolation and `root` is the caller's root when a
  sibling box is needed. Only the aggregators that page or sort across
  kinds (`BoardSnapshot`, `OverviewSnapshot`, `TaskCounts`, `ListTasks`
  without a project, `SyncGithub`) stay on the root with the `*_of`
  readers: carrying rows between abilities means walker `has` fields, and
  those ship in the response. The one
  exception is `services/github/events.jac`: `GithubEvent` is a webhook-protocol
  walker (`/webhook/GithubEvent`, never `/walker/`) whose caller is GitHub,
  authenticated by the runtime's signature check before the walker exists.
  It runs as the system identity and only queues the delivery in the shared
  docs store; `DrainGithubEvents` (and every `SyncGithub`) applies the queue
  in the workspace's own session, so no walker ever writes a foreign root.
- **No aggregator loads the task history.** A predicate inside a graph
  reference (`[box-->[?:Project]-->[?:Task, status != "Done"]]`) compiles
  to one SQL statement and loads only the matching rows (pushed: `==`,
  `!=`, `<`, `<=`, `>`, `>=`, a comma is AND, a trailing field name or
  `-field` orders, `[:n]` bounds; no OR, and a left side must be a declared
  field name, else E5094). The readers in `models.jac` are those queries:
  `open_tasks`, `done_since`, `done_before`, `working_tasks` (the working set across projects; the board reads
  its project's `project_working`), their `project_*` twins, the per-step
  lookups, the column readers (`step_column_peak` and
  friends, for the drag order) and the GitHub lookups (`tasks_by_issue`,
  `tasks_by_pr`, `children_of`, `status_peak`). Only `all_tasks`,
  `done_tasks` and `done_before` load history, and only a search (`q`, the
  palette too) or a `tag` filter on a history scope of `ListTasks` calls
  them: the store has no substring or list-membership predicate yet
  (jaseci-labs/jac#9413). Every other `older` / `done` / `all` page is
  answered in the store by `services/tasks/history.jac`: scope and filters
  become predicates, the sort an order ending in `Task.row_key` (the jid,
  so a page cut is exact), `[start:end]` the page. A total comes from the
  tallies; only under a filter is it `len()` of the reference, which on
  0.37.21 reads the matching rows for a signed-in caller (the store counts
  only without one, jaseci-labs/jac#9416), so the step sort walks columns
  with LIMIT windows instead of counting them. The filter set is chosen per request, so it builds the query from
  `jaclang.lib.jaclib` (`GraphQuery`, `QHop`, `QPred`, `QOrder`, `refs`),
  the parts a graph literal compiles to, over a fixed list of fields. Sort
  keys are fields kept by `Task.keep_keys` wherever title, category,
  priority or due date is written (`CreateTask`, `UpdateTask`,
  `file_issue_item`): `title_key` / `category_key` are `sort_text` (the
  lowercase text's UTF-8 as hex, one order under any collation, the order a
  Python sort of `.lower()` gives, which merging several parts needs),
  `priority_rank`, `due_key` (undated last); `ensure_keys` fills a project
  once (`Project.keys_at`), and a request that filled keys pages what it
  loaded, since the store cannot see those writes until the next one. A
  board column (the step sort and the `column` filter) is its own step plus,
  in the first column of a kind, one part per status of that kind with every
  current step id excluded (`board_columns`). All-time totals are tallies kept on write:
  `Project.task_total`, `done_total`, `seeded_done_total` (created already
  Done: history, not throughput), the Overview's weekly history
  (`Project.week_added` / `week_finished`, keyed by the week's Monday from
  `history_days` and `week_start`, filled once per project by
  `ensure_history`, which `TaskHistory`, `TaskCounts` and
  `OverviewSnapshot` call, and moved by
  `shift_history` on the same writes plus the sync's `reseed`) and
  `Projects.categories` (exact: `note_category` adds, `forget_category`
  drops after a two-row lookup).
  `count_task`, `rehome_task` and `Task.set_status` move them; `CreateTask`,
  `DeleteTask`, `UpdateTask` (category, re-parent), `file_issue_item` and
  the sync's date corrections (`reseed`) are the write points. A task
  carries `project_id` (written wherever the container changes:
  `rehome_task`, `file_issue_item`), so `hydrate_rows` / `rows_from`
  build a page from fields plus `task_names` (the project names), never a
  hop; `to_view()` still hops and is for a single task. **A list reports
  `TaskRow`**, what the board row, the roadmap bar, the step
  panel and the Overview's queues render: the note's first line as
  `note_lead` (200 characters) and `checklist_done` / `checklist_total`
  instead of the notes and the items, and no `gh_assignees`,
  `gh_synced_at` or `pr_review_state`. `TaskView` is a `TaskRow` plus
  those (`obj TaskView(TaskRow)`, built as `TaskView(**vars(row), ...)`),
  reported by `GetTask` and every task write, so a page splices a reported
  view straight into its rows.
  `ensure_tallies(holder)` in `services/util.jac` fills tallies, link
  fields and a missing `done_at` for a project whose `tallies_at` is empty
  (one full load, once; `SaveProject` stamps a new project) and every
  counting or listing walker calls it first. Two runtime facts shape this:
  a field write is not visible to a pushed query later in the same
  request, only to the next one (verified on 0.37.18 in scratch apps,
  jaseci-labs/jac#9264, still open at 0.37.21), so a walker that writes
  and then looks the same row up keeps it in a local (the sync's lookup
  caches, `others()` in `MoveTask`, the `except_id` in `forget_category`);
  and nothing pushes an `in` yet: through 0.37.18 `jac fmt` collapsed
  `field in list` inside a filter into one name (`ninwanted`; fixed in
  0.37.19), so short lists loop one query per value and a GitHub page over
  `LOOKUP_ONE_BY_ONE` numbers runs one range query kept to the page in
  Python; a pushed `in` is a follow-up. Loading costs
  about 0.2 ms per Task row locally plus 1 to 2 ms per query, so a walker's
  time is its working set: 209 rows at 1,500 tasks is about 60 ms.
- **The browser caches a declared reader for 60 s; the task lists are
  never cached.** The runtime caches a walker call (key: walker plus fields,
  in-flight dedupe, cleared by `jacSetToken`/`jacLogout`) only when the
  served effects table (`endpointEffects` in the shell's `__jac_init__`)
  says `unknown: false, writes: []`; any other call invalidates every cached
  reader before and after it. The compiler's effect pass marks a body
  unknown on any call it cannot classify (`len`, `sorted`, `.sort`,
  `.append`, `str`, an `obj` constructor) and a writer on `++>`, `del` or an
  attribute assignment, so a cacheable reader keeps its abilities to
  `visit` and `report` and does the work in a same-module `def` under
  `@effects(reads=[...], writes=[])` (`import from
  services.compat.jaclang.lib.effects { effects }`): a decorated body is not
  scanned, its declaration is merged, a decorator on the walker itself is
  ignored, and a helper that another module imports is not recognised
  (`workspace_view`, imported by `board.jac`, lost its decorator;
  `GetWorkspace` reports through its own `read_workspace`), so a reader's
  helper is its own. **Import the stand-in, not `jaclang.lib.effects`.** Since
  0.38 the native kernel ignores the real decorator (jaseci-labs/jac#10410), so
  a helper with any unclassified call turns its reader `unknown`; a warm
  `.jac/cache` can hide that, so judge it on a cold boot. The stand-in is
  honoured because it compiles from source at a path ending in
  `jaclang/lib/effects.jac`, so do not move it; delete it and restore the
  import once a release carries jaseci-labs/jac#10447. Declared: `GetWorkspace`,
  `ListProjects`, `ListRoles`, `GetFlowLine`, `GetFlowLineMeta`,
  `ListRepos`, `GithubStatus`. Never
  declare a task list (`BoardSnapshot`, `ListTasks`, `OverviewSnapshot`,
  `ListLogEntries`, `TaskCounts`, `TaskHistory`, `RoadmapSnapshot`,
  `ListStepTasks`): a colleague's move, a webhook drain applied on the
  server or a sync from another tab would be invisible for up to 60 s.
  The flip side: an unknown call flushes every cached reader before and
  after it (a walker's `reads` is always `["*"]`, so nothing narrows it), and
  every page fires a task list in the same batch as `GetWorkspace`, so the
  runtime's cache alone never serves the workspace on those pages. That is
  why `lib/workspace.jac` keeps its own: `loadWorkspace` answers the last
  view while it is younger than 60 s and shares one in-flight read,
  `rememberWorkspace(view)` lets the board prime it from `BoardSnapshot`
  (`BoardData` carries the whole `WorkspaceView`), `forgetWorkspace()`
  drops it and `forgetSession` drops it too. **Every client call site that
  writes roster data calls `forgetWorkspace()` right after the write, before
  its refetch** (projects, the seeded flow line, repos and their switches,
  the GitHub connection, a sync, a saved filter set, the org rename through `patchProfile`); a new writer must do
  the same or the next page shows the old roster for a minute. **A task
  write that can change a project's open count calls `recountProjects()`**
  (a board move into or out of Done, a save or delete from the sheet on the
  flow line page and the roadmap): it reads
  `ListProjects` into the cached view and fires `flowline:workspace`, so the
  sidebar's count and the Settings window's Projects table follow at once. The board's
  own save and delete need no call: they reload with the workspace. Recognition can vary between
  builds, so `tests/smoke/api_gate.py` asserts the served table per build
  (the readers cacheable, the task lists not, the mutators writing) and
  `browser_gate.py` counts the requests (board, flow line, roadmap, board
  make one `/user/me` and no `GetWorkspace`; a project saved on the Projects
  section then the Overview makes exactly one). Since 0.38 a clean build ignores `@effects`
  (jaseci-labs/jac#10410); the stand-in above keeps the readers declared,
  and `EFFECTS_REGRESSION` in the API gate, empty now, names any reader
  that may only warn while a regression is open. The sidebar's projects
  list never reads the workspace: `rememberWorkspace` fires
  `flowline:workspace` and the sidebar
  redraws from `cachedProjects()`. The trap that hid the cache
  until Sep 2026: a server `def:pub` in a module the client imports
  (`statusChip` in `components/flowlines/kinds.jac`) makes that module
  register a partial effects table at load, which the runtime uses instead
  of the served one, so every walker took the writer path. No server
  `def:pub` in a client-imported module, ever; `kinds` is pinned client and
  exports with `:pub` (the browser gate's first check is this table).
- **List walkers page, and build their rows in a local.** A walker's public
  `has` fields are serialised into the response (`data.result`) beside
  `data.reports`, so an accumulator field (`has results`) ships every row a
  second time. Rows go in a local and are reported once. Anything that grows with history (`ListTasks`,
  `ListStepTasks`, `ListLogEntries`, the GitHub walkers) takes `page` /
  `page_size` (1-based, clamped by `page_bounds` in `services/util.jac`) and
  reports one page object (`TaskPage`, `LogPage`, or the GitHub dict) with
  `rows`, `has_more` and `total`. The scope and a category filter are
  pushed into the query (`pool_of`), the other filters and the sort run on
  those rows, and the page alone is hydrated. Roster-sized lists (projects,
  roles, repos, steps) stay whole. `ListTasks` has a `scope`:
  `working` (open plus Done reached in the last `done_days`, what the board
  renders, `older` counting what the cutoff left out from the tallies, on
  an unfiltered page only), `older`, `done`, `all`; `q` is a server-side
  title search ranked exact, prefix, contains (the palette and the MCP
  `list_tasks` tool search through it). `scope_total` on every page is the
  scope's count with no filter on (the pool when the page loaded the whole
  scope, else a tally or one more pushed read). `ListLogEntries` orders a day
  by stamp, newest first, the order every view shows, so a page fetched
  behind the first only adds rows below what is on screen, and it pages
  in the store: whole days are skipped on `LogDay.entry_total` and a day
  answers its slice ordered by `LogEntry.sort_key` (the stamp as digits,
  then the jid, so unique), which makes a page load its own rows only.
  Both are kept on write by `note_entry` / `forget_entry` in `models.jac`,
  so a new writer of log entries must call them; a day from before them
  (`entry_total` -1) is keyed and counted once by `fill_day` on its first
  read. A GitHub import logs once per batch (`log_imports`, called at the
  end of `ImportIssues`, a sync pass and a drain): one issue keeps its own
  line, more grow the day's `Imported N issues from org/repo` line for that
  repo and status (`item_count`, no task). Task events are the log's only
  writers (`record_task_event`, `log_imports`); nothing writes an entry by
  hand. The log's counts (`log_totals`, the Overview's `logs`) read each
  day's `entry_total`, kept by the same helpers; `fill_day` tallies a day written before them, once, and
  folds a backfill of more than `IMPORT_FOLD_MIN` single import lines for
  one repo and status into the day's batch line. The Overview's blocked
  reasons are one pushed query per blocked task (`blocked_lines`), no log
  load. `GetFlowLine` counts and
  `ListStepTasks` lists the same working set (`done_days`), so a done step
  shows recent Done the way the board's column does; the count's pass over
  that set also keeps each step's first two titles (`StepView.task_titles`,
  the panel's order), so the Lanes view's close zoom reads them off
  the line and makes no request.
  The Overview adds up history through `TaskCounts` and its snapshot's
  tallies rather than loading it; `TaskTotals.done_by_day` (this week's
  moves to Done per weekday) comes from the week's Done rows it already
  reads. Every ordering ends in the jid, so a row cannot swap
  pages between two requests (sorts are stable, so a `jid` pass first and
  the real key second gives a deterministic tiebreak).
- **AI agents** (`services/agents/crew.jac`, `keys.jac`; `root ++> Agents ++> Agent`
  and `root ++> AiProviders ++> AiProvider`): an agent plays one `Role` (`role_id`),
  wakes on `steps` (jids) in its `projects` (empty means all) and runs on a coding agent
  (`runner`, a key of `ACP_AGENTS`: `claude` or, since part 3 of #222, `codex`) on the
  workspace's own key for that agent's maker (`model` is `provider:name`; `AI_PROVIDERS`
  holds `anthropic` and `openai`, and `openai:` with no name is Codex's own default). `AGENT_TOOLS`, `AGENT_DUTIES` (`implement` only)
  and `AI_PROVIDERS` in `constants.jac` are the registries. **Each role that owns a
  step has one agent, and nothing else runs** (#196): `role_agents` makes it
  (`Agent.for_role`, named for the role, the role's steps by `sort_order`, the
  `implement` duty and its tools, `ROLE_AGENT_MODEL`, the first of `ACP_AGENTS`),
  called by `SeedWorkspace` and, for a workspace seeded before, by the first
  `ListAgents` (`ensure_role_agents`; two first reads at once could make two, which is
  accepted). `queue_agents` queues `agents_on_step`, which takes role agents
  only, and `AgentRun.responsibility_id` names the `Agent`. A coding run is recorded
  under `implement`, with `kind` set, its repository in `pr_repo` and a `pr_number` of 0;
  a review run from before #195 has an empty `kind` and is history. **There is no create
  and no delete:** `SaveAgent` edits the skill file, coding agent, model, repository and
  commands of a role's agent only (an empty or unknown id is `not_found`), refuses a change of
  `role_id`, `steps` or `duties` (`fixed_by_role`) and ignores every other field.
  **`UseAgent`** sets coding agent, model and key for every role or one (`agent_id`) in
  one write and starts nothing; `main_runner` is the agent most roles have, which the bar
  speaks for (`AiSettings.runner`), and `StartAgents(runner)` with another one moves every
  role to it. **The picker lists the rows of `ACP_AGENTS`
  only**, so a row is added once its agent has run in the sandbox. **The chat stays on
  Claude** whatever the roles run on (`WorkspaceView.chat_needs_key`, `ChatKeyNote`).
  An agent made by hand before #196 is an "older" agent: stored, never listed, queued,
  edited or deleted. **Agents are always on: there is no switch, one or many** (#222).
  `agents_started(holder)` is the one test: `AgentRuns.enabled`, the record that a person
  pressed Start agents, and a role agent with a key to run on. **A key counts only through
  `AiProvider.holds_key()`** (`has_key`, `key_trouble`): an OpenAI key saved before #195
  was for reviews, so it counts only once given again (`for_agents`, set by `keep_key`;
  `old_keys` in `AI_PROVIDERS`).
  `StartAgents` sets it with the first key or on the one saved (all or nothing; `no_sandbox`
  while `FLOWLINE_SANDBOX` is unset), and `RemoveProviderKey` clears it once no role agent
  has a key left, which cancels what runs; a key removed while others remain cancels the
  runs on it alone. `SaveProviderKey` alone starts nothing, so a workspace that had a key with
  AI off waits for a person. `Agent.enabled` is read by `came_on` alone, for the one note
  that says which agents came on, until `SeenAlwaysOn`. A key its maker turned away is
  `AiProvider.refused_at` (`note_refused`, on the bridge's `SIGN_IN_FAILED` words, from a
  run or a chat; `TestProvider`, which signs with the provider's `headers`), cleared by a new key or a test that answers, and
  nothing starts on it. What a landing cannot queue (`why_not`) is in the move's log line
  and is never queued later, so no text may say that it waits. `ListAgents(today, monday)` reports each agent's
  runs today, open runs and the week's runs, done, cancelled and tokens
  (`run_counts`, pushed `queued_at >= since`), read by the page and the Overview.
  **An agent's skill file** (#222) is `Agent.prompt`, 8,000 characters at most
  (`too_long`), and always read through `skill_of(a)`: empty, or the one text every agent
  had before, means Flowline's version, `starting_skill` (`ROLE_SKILLS` in
  `constants.jac`: a line for the role and a section for each step it owns), so a role
  nobody edited follows when that text changes. The old `rules` field is read onto the
  end until the next save joins the two. `AgentView.prompt` is the whole file and
  `starting` Flowline's. A run is told the task, the step it landed on, the skill file,
  then `READ_ONLY`, or `MAY_EDIT` on a run that may edit (`coding_prompt`), which no
  file can move. **The repository of a run**
  is the task's own, else `repo_of_project` (the project's only one, or the main one
  `SetMainRepo` keeps in `Project.main_repo`, picked on the project's Settings tab), else the
  `repo_id` saved on the agent before then, which no page sets; the chat takes the
  project's too.
  **Only a run on the step a pull request leaves from may change the checkout**
  (`edits_here`: an arrow into a `needs_pr` step, Building on the seeded line, and
  `edit_repo` in the agent's tools; #120 item 15). The job's `policy` (`edit`, `mode`,
  `commands`) is what `bridge/policy` decides Claude's asks by, and nothing pushes yet.
  **A run clones with a token for its one repository** (#231, item 18): `repo_token` in
  `services/github/util` mints Contents write for a run that may edit and read for the
  rest and the chat, on the start's thread (`start_run`, `start_chat`: the tick never
  calls GitHub), into the job's `repo.clone_token` alone, never cached or stored. A
  write token GitHub refuses skips the run with its reason, one it does not answer
  loses the attempt, and a read token that fails clones without one. What the
  installation holds is `GithubConnection.contents` (`learn_contents`, the install and
  `installation` deliveries); `why_not` and `claim_run` skip an edit run while it is
  short (`contents_short`). The bridge asks for a fresh token past `repo.fresh_seconds`
  (`fresh_token` in the sync, `repo_token` in a later reply, minted at most once a
  `FRESH_GAP`). Settings › GitHub says so while it is short (`ContentsNote`).
  Without a connection a clone carries no token, and an edit run pushes nothing.
  **A Building run's change becomes a pull request** (#232, item 19): the job says
  `push` for an edit run with a connection on a task with no open pull request in that
  repository (`open_pull_of`). After `end_turn` with files changed the bridge holds the
  push for a person in suggest mode (`Run.hold`, ask ref `push`, the whole diff; every
  role agent is suggest, so Codex too), then commits once through `Run.kept` as the
  App's bot (`bot_author`) and pushes `flowline/*` with the run's token
  (`Run.ship`); a change holding a run secret is never pushed. The result's `push`,
  `branch`, `base` and `head_sha` keep the run `running` while `services/agents/pulls`
  opens the pull request on a thread with the installation token (`open_pull`, a 422
  found by head, three tries); the next tick links it (`pr_link`, `pr_number`, an
  empty `gh_repo`), and moves the task along the one arrow out of the run's step that
  takes a pull request, after `refusal`, with `land_on_step(..., quiet=True)` (the
  tick never calls GitHub), or leaves it where a person put it. A run on a task's open
  pull request carries its `pr_number` and checks out `refs/pull/<n>/head`.
  **A run on Building on a pull request Flowline opened is a follow-up** (#121, items
  24 and 25): `follow_up_of` numbers it when it is queued, `claim_run` gives it the pull
  request's own branch (`pull_branch`) and `push`, `start_run` adds the review to its
  prompt (`review_notes` in `services/github/util`: writers only, no bots, 8,000
  characters), and its push links at once (`link_pull`, "pushed to"), so the task goes
  back to In review with one more commit and no second pull request. A person's move
  back counts as a review's. Past `RUN_LIMITS["rounds"]` (3) no run is queued
  (`rounds_used`). A pull request someone else opened still gets nothing pushed.
  **An ask that needs a person makes the run wait** (#229): the bridge sends it with
  every sync (`Line.ask`, one at a time, the agent's once options only), the sync's
  `keep_ask` stores it and turns the run `waiting` until `ask_until`
  (`FLOWLINE_RUN_ASK_SECONDS`, 30 minutes), `AnswerPermission` keeps a person's choice,
  the next sync hands it over, and the first sync without the ask turns the run
  `running` again: the status has that one writer. The wait is left out of the run's
  time in both places (`AgentRun.waited`, `Run.worked`), each ask moves the run's
  tokens' end on (`stretch_run_tokens`), and nobody answering fails the run
  (`NO_ANSWER`). A waiting run counts as open everywhere a running one does
  (`OPEN_RUN`, `active_run`, `open_run_count`, `run_counts`, `tend`, `CancelRun`); a
  chat never asks. No MCP tool answers an ask: a run's own token opens `/mcp`.
  `ACP_AGENTS` and `RUN_LIMITS` are its registries. A stored node holds typed
  objects, never `any` (E1229), hence `RunAsk` and `RunResult`. A run's sandbox
  calls back with one of two tokens (`services/agents/runtokens`, `RunToken` rows under
  `root.shared`): `read_run_token(token, scope)` takes the scope the route needs.
  `make_run_tokens` deletes the run's old pair first. The agent's one opens `/mcp`
  (`caller_of` in `services/mcp/server`): the reading tools on its task's project only
  (`run_reads`, `only_own`: `get_workspace` lists that project alone, another project
  is refused), and the writing tools on the run's own task only, without `NOT_IN_A_RUN`.
  The chat's token reads the whole workspace. **Coding runs have a lane of
  their own**, `services/agents/coding`: a `@schedule` function, with
  its own rows in the queue (`QueuedWorkspace.lane`) and no lease (the store refuses the
  second of two claims). A tick (`tend`) settles a stored result, loses a run whose
  lease lapsed (three tries, counted from `AgentRun.tries_from`), claims what there is
  room for, commits, and only then starts and stops sandboxes, on threads. A quiet tick
  writes nothing. `CancelRun` on a running or waiting
  coding run sets `cancel` and the run ends when its bridge does; `RetryRun` keeps
  `attempts`, since events are numbered by attempt. A fresh commit queues nothing.
  The gates' knobs are `FLOWLINE_RUN_SECONDS`, `FLOWLINE_RUN_LEASE_SECONDS`,
  `FLOWLINE_RUN_ASK_SECONDS`, `FLOWLINE_RUN_BACKOFF_SECONDS`,
  `FLOWLINE_REPO_TOKEN_SECONDS`, `FLOWLINE_RUN_STEPS`, `FLOWLINE_RUN_COST_CENTS`,
  `FLOWLINE_RUN_EVENTS` and `FLOWLINE_SANDBOXES_AT_ONCE`. **An attempt has three
  limits** (#233), kept on the run at the claim (`AgentRun.limits`): its time, its
  steps (tool calls, which the bridge counts) and its cost, which only Claude has:
  its adapter reports the cost only when the prompt ends, so the limit goes to it as
  `maxBudgetUsd` (`budget_path` in `ACP_AGENTS`). Neither agent reports tokens during
  a turn, so never write that a run stops at a token limit. A limit's stop fails the
  run with `limit_words`; a sync past one marks `limit_passed`, and `watch_run` fails
  a run whose bridge goes on a lease later. An attempt keeps `EVENTS_CAP` rows, the
  job's `limits.events` too. No diff outlives its ask, so nothing prunes them. The
  server runs `SANDBOXES` at once (coding runs and chats, counted from the store by
  `sandboxes_up`), and `QueuedWorkspace.served_at` takes workspaces in turn.
  **The chat is a lane of its own** (#197,
  `services/agents/chat`, `run_chats` every 2 s): a `ChatSession` under `AgentRuns`
  keeps its asks (`list[ChatAsk]`) and its `RunEvent` rows, and a `turn` event (`ref`
  the ask's number, `status` the stop reason) moves `answered`. It runs Claude on
  `ROLE_AGENT_MODEL` with the workspace's key whether or not the agents were started. A
  workspace has one chat sandbox (`RUN_LIMITS` `chat_sandboxes`, out of
  `sandboxes_at_once` 3), handed to a waiting chat by `tend_chats` once the running one
  has answered everything; it keeps 20 chats (`forget_old_chats`). Its tokens are
  `bridge` and `chat`: the chat's `/mcp` caller reads, and writes with
  `CHAT_WRITES` alone (`create_task`, `move_task`, `update_task` for `CHAT_FIELDS` only: the due date
  and pull request link an entry rule asks for, #277), only while a message waits for its
  answer and Stop was not pressed (`chat_refusal` in `services/mcp/server`); the panel then
  sends `flowline:refresh`, which the board, flow line, roadmap and Overview reload on. The
  bridge takes each ask from the sync reply's `prompt`, sends `session/cancel` on
  `halt` (`StopChat`), and stops itself after `chat_idle_minutes` (10;
  `FLOWLINE_CHAT_IDLE_SECONDS` for the gates); `chat_idle` ends one that did not, and a
  sandbox lives two hours at most. The next message then starts a new sandbox told the
  conversation so far (`chat_preface`, `chat_memory`). **A repository's own agent
  settings must stay off**: for Claude `session_meta` in `ACP_AGENTS`, for Codex
  `/etc/codex/config.toml` in `bridge/Dockerfile` (`/work` untrusted, no hooks, apps or
  plugins, no stored login). Without them a repository
  runs its own hooks, key helper and tool server and picks the model, and the bridge is
  never asked. So the prompt tells the agent to read AGENTS.md or CLAUDE.md. Claude's
  field allows Flowline's own tools, since the bridge's policy would refuse them. **Codex runs in
  `agent-full-access`** (`ask_mode`): its own sandbox needs namespaces our container
  does not give, so it asks nothing and runs any command; what holds it is the container,
  `way_out`, and **a checkout no agent can write off Building, and a `.git` none ever
  can** (`umask` 027 and a `chmod` in `bridge/git`, and `shut` on an edit run's `.git`;
  the agent reads it through the `checkout` group). Its key goes over the
  protocol (`sign_in`, ACP `authenticate`), never into its environment, and is a secret
  for `Relay.hide` like `agent.env`. Never write that Codex asks before a command. The
  bridge reports through `services/agents/runapi` (`POST /agent-runs/sync` and
  `/result`, shaped like `/mcp`: no `root`, and an exception is let out). A quiet
  sync must write nothing: it comes every 2 seconds. `services/agents/sandbox` starts
  and stops the place a run works in, on the host `FLOWLINE_SANDBOX` names: `docker`, a container from `bridge/Dockerfile` (Docker 28 or newer,
  the bridge and the agent as two users), `sandjac`, the same image on a Sandjac host
  (`FLOWLINE_SANDJAC_URL`, `_KEY`, `_ISOLATION`), or `fake`, a plain subprocess for the gates
  that isolates nothing. What runs there is the app `bridge`, one file with no runtime
  beside it: `exojac build bridge --target linux-x86_64` (or `linux-aarch64`), then
  `docker build -t flowline-bridge -f bridge/Dockerfile dist`; the fake host runs the
  one `FLOWLINE_BRIDGE` names. A container reaches only what `way_out` names, through
  `bridge/egress`; a new address goes there. GitHub is the bridge's git alone: the job's
  `repo.proxy_key` (made per sandbox by `docker_start`) goes to git through `proxied`,
  and the proxy, given only its digest, answers the agent `407`. **Claude's model key is the
  bridge's too** (S11, `bridge/model`): the job lends it (`agent.lend`, from `base_env` in
  `ACP_AGENTS`), Claude gets a stand-in and `ANTHROPIC_BASE_URL` naming a door on 127.0.0.1
  that puts the key on each request, and the model's address takes the proxy key as
  GitHub's does, so Claude reaches it only through the door. `FLOWLINE_ANTHROPIC_BASE` moves
  the model (the acp gate's stub). It calls back to `own_address()`:
  `JAC_AUTH_ORIGIN`, else the listen address, which on Linux must be one Docker's bridge
  network reaches. `bridge/run` is one run: clone (`git`),
  one agent over the Agent Client Protocol (`acp`, written by hand), its updates as
  numbered events (`relay`), the sync every 2 seconds (`sync`), and every ask decided
  by `policy` (a table by tool kind and mode; paths outside the checkout or under `.git`
  refused, and allow is always allow once). Three rules hold there: no module that embeds CPython
  (`traceback`, `typing` and `difflib` do; CI checks the build is one file), git never runs on the checkout's
  own `.git` once the agent has started (it uses `Run.kept`), and every text that
  leaves goes through `Relay.hide` (every value of the job's `agent.env` is a secret; a
  setting that is not goes in `open_env`). `bridge/test/run.test.jac` plays whole runs
  against `tests/smoke/fake_agent.py`. The docs say all of this for a reader
  (`concepts/coding-runs`, `api/run-api`, `get-started/sandbox-host`, whose
  note lists what the security review, `concepts/sandbox-review`, accepted: keep the
  two and `concepts/security` in step), so a change here
  changes them. Never write that a run "runs no command": Claude runs read-only ones
  (`ls`, `cat`) without asking, and Codex any.
  **Agents never use the platform's key.** A key is sealed with
  `FLOWLINE_SECRETS_KEY` (`seal` / `unseal`, Fernet), never reported (only
  `key_last`), opened in the coding lane's tenant context by `provider_credentials`
  and handed to that run's sandbox only. A key saved before #195 for a custom address
  stays sealed and unused, and so does an OpenAI one until it is given again;
  `RemoveProviderKey` still forgets it.
  Tokens count against `AiProviders.day_tokens`
  (`tokens_left`, `note_tokens`). An agent's tools and access come from its role's
  duty, never from a save, so a prompt can never widen access.
- **A project that runs on its own** (#276, `Project.on_its_own`, `SetOnItsOwn`, the
  `OnItsOwn` switch in Settings › Projects, off until a person turns it on): a task
  moved onto Ready goes on to Done with nobody asked. **Verdicts are on the arrows**
  (a transition's `verdict`, `link_verdicts` in `SETUP_TEMPLATE`): `valid`,
  `needs_design`, `designed`, `changes`, `approve` (the arrow a merge takes), `clean`;
  every step offers `hold` and a done step `summary` (`offered_verdicts` in
  `services/agents/verdicts`). A run ends with `finish_step` on `/mcp` (`give_verdict`:
  one its step offers, its own task, the saved keys taken out of the comment), the
  prompt's last section lists them (`finish_words`), so no skill file drops them, and a
  run is told what the step before said (`before_words`). On the settle `follow_verdict`
  moves the task (`land_on_step(..., quiet=True)`: entry rules, one log line, the next
  agent queued); a change needs no verdict, since its pull request moves the task. There
  an ask is refused at once ("nobody watches this run") and an edit run pushes with no
  hold. **GitHub writes are the outbox's** (`services/agents/outbox`): the tick only
  records (`plan_post`, `AgentRun.post`), and a thread posts the verdict's comment (on
  the issue; In review's as a COMMENT review on the open pull request, since GitHub lets
  no App approve its own), the move's labels, the close at Done (whatever `auto_close`
  says; `close_issue` reads the issue first, since the merge closed it and the App's own
  close is dropped as an echo) and the merge. A run's last message is its pull request's
  description, less a paragraph naming `finish_step` (`pull_summary`). **`approve` merges** only a pull request Flowline pushed, at the
  commit its review read (`pushed_head`), once its checks pass (none means go; read every
  `FLOWLINE_CHECKS_POLL_SECONDS`, up to `RUN_LIMITS["checks_minutes"]`), by the first
  method the repository allows (`services/github/merge`), then lands the task on Final
  check itself, since the App's own merge event is dropped. A `changes` past
  `RUN_LIMITS["rounds"]` keeps the task (`rounds_over`). **Final check edits once**
  (`after_merge` and `edit_spent` in `services/agents/runs`: the step a `pr_merged`
  arrow leads into, on such a project only, until a run of the task there pushed): a
  second pull request from the base branch ("a cleanup pull request, after #N") moves
  the task back along "polish needed" for the same review and merge, and then Final
  check reads only. A Software team line seeded before gets its verdicts
  (`WorkflowSteps.verdicts_at`) and that arrow (`links_at`, `add_links`, `link_added`)
  once, from `ensure_verdicts`. The run's card draws the verdict (`RunVerdict`). **Code
  reaches the base branch with nobody looking**: every page that offers this says so,
  and it is for test repositories. A task straight through is 5 runs, 7 with the
  cleanup: a real one (27 December 2026, Sonnet 5.5) went Ready to Done in 2 min 18 s for
  $0.23 (`concepts/coding-runs`, "One real task"). **No run tests the change** unless the
  test command is in the agent's `commands` (an edit run only; the Agents page's
  Allowed commands, `AgentCommands`, under an edit role's skill file), since
  nobody answers an ask, and a repository with no checks merges at once.
- **`constants.jac`**: `STATUSES`, `PRIORITIES`, `STEP_KINDS`, `KIND_COLORS`,
  `KIND_STATUS`, `STATUS_KIND` and `FLOW_LINE_TEMPLATES` as `glob`s shared by
  client dropdowns and server validation.
- **`main.jac`**: the site's entry (`app`, and the stylesheet import). It
  lists no walkers: `archwire.jac` puts `models` and `services.*`
  in the `api` space, and a module names another only through a wire there.

### The flow line drives the board

**Flowline sets the flow line; nobody edits it** (#192). `SeedWorkspace`
(`services/flowlines`) seeds the Software team line (`SETUP_TEMPLATE`, seven
steps, four roles) into an empty `WorkflowSteps` box, from setup or the flow
line page's empty state, and reports the steps it finds otherwise; no other
walker writes a step or an arrow, and `/flowlines` only shows the line ("Set by
Flowline" where Edit was). A workspace set up earlier keeps its own steps,
read-only, so **nothing may assume the seven names**. **The
board's step groups ARE those steps**, in the order the canvas reads left to
right (`x`, a tie falls to `sort_order`), stacked top to bottom, so the two
views cannot disagree. A page counts or lists steps from its `columnKeys`,
never from `steps`, which the server sends by `sort_order` (#41).
The feature was called "workflow" until Aug 2026; the archetypes keep that name.

Each step carries a semantic `kind` (`start` / `active` / `handoff` /
`blocked` / `done`) behind its name. **Roughly thirty places key
behavior on what a status MEANS** (`Done` is terminal, `Blocked` needs
attention, `Review` is a handoff), so every task write sets `step_id` *and*
the mapped legacy `status` via `KIND_STATUS`. Insights, GitHub sync and the
log therefore never learn what a step is; keep it that way rather than
teaching them.

**Write `status` through `Task.set_status(status, stamp)`, never by
assignment** (a constructor passes `done_at` itself). It stamps `done_at`
when a task enters Done and clears it when it leaves; `done_day(t)` and
`moved_to_done(t)` in `services/util.jac` are the done date (falling back to
`updated_at` on older rows) and the rule that a task created straight into
Done is history, not throughput (`seeded_done` in `models.jac`, which the
`seeded_done_total` tally counts). The Overview's weekly Done count,
`TaskHistory` (burn-up, throughput), the snapshot's done-in-period and the
board's working scope (the pushed `done_at >= cutoff`, the same test as
`done_day` once `ensure_tallies` has filled every Done row's `done_at`) all
read those two, so they agree. `set_status` also moves the project's Done
tallies, which is one more reason never to assign `status`. A GitHub import writes the
issue's own `created_at` and `closed_at`, so a closed issue lands in the week
it was really closed and ages out of the board like any other task;
`SyncGithub(full=True)` re-walks a repo and corrects rows an earlier import
stamped with the sync time.

**The flow line automates itself.** A step's entry rules
(`needs_due_date`, `needs_pr`, `WorkflowStep.refusal`) gate every move onto
it: `MoveTask` / `UpdateTask` keep the step and report `TaskView.refused`,
`CreateTask` creates nothing, and the pages check first with
`moveRefusal` (`components/flowlines/kinds.jac`). A transition's `trigger`
(`TRANSITION_TRIGGERS`: `label` with its `github_label`, `pr_merged`,
`changes_requested`) moves a task out of the step it leaves when the sync or
a drain sees the fact: `follow_trigger` / `land_on_step` in
`services/tasks/tasks.jac` (a drag's landing, hand-off and log line), called
from `services/github/github.jac`. Labels fire on being newly added
(`Task.gh_labels` / `pr_labels` hold what was seen), a PR links to the task
whose issue its body closes (`pr_task`), and a merge a `pr_merged` arrow
takes skips the repo's `auto_done`. `tests/smoke/automation_gate.py` drives
all of it against the stub.

Tasks with an empty `step_id` (written before flow lines existed, or whose step
was deleted) fall back to `STATUS_KIND[status]` and render in the first group
of that kind (the board's `columnKeyOf`, the roadmap's `stepGroups`); an org with no flow line at all falls back to `STATUSES`. Both
fallbacks are load-bearing: do not assume a task has a step.

### Every page is scoped to one project

The board, the flow line and the roadmap show one project; the Overview is
workspace-wide. **The project is a scope, not a filter**: it lives in this
browser under `PROJECT_KEY` (`lib/project.jac`, `currentProject()`), and
the sidebar's Projects list, the pages' `ProjectLine` picker (the only
picker on a phone) and a default all go through `pickProject(id)`, which
stores it and fires a `flowline:project` window event every mounted page
listens to. `BOARD_FILTERS` has no project key and a saved set never
carries one; `forgetSession` clears the pick with the other session keys.
`BoardSnapshot`, `GetFlowLine` and `ListStepTasks` take `project_id`, and
an empty id is the default project: `default_project(root)` in
`models.jac`, the earliest-created active one (`Project.created_at`,
stamped by `SaveProject`; a project from before the stamp sorts first, then
name, then jid). `BoardSnapshot` answers the default for a foreign,
archived or unknown id too and reports the project it used
(`BoardData.project_id`), and the board then calls `pickProject` with it so
every page follows. `RoadmapSnapshot` needs a project (a missing or
foreign one reads empty). The client's copy of the rule is
`defaultProject(projects)` in `lib/filters.jac`. Picking another project
fetches its working set (`setProjectFilter` calls `loadBoard`); the rows on
screen stay until the new set lands: `matches` filters rows by project only
while `loadedProject` (the project the loaded rows belong to) equals
`fProject`, else every row would blank for the length of the fetch. The API gate's parity suite reads both walkers per
project and sums them.

### Security model: the one thing not to regress

Isolation is structural: authenticated walkers run on the caller's own root, so
`[root --> …]` cannot reach another tenant. `jobj(id)` is owner-gated on
0.37.7 (a foreign root or node resolves to `None`, even for the system
identity), **but resolution is still not authorization.** Every jid-addressed
mutation must call `owned(holder, target)` (or go through the `find_task`
lookup base) before touching anything. `owned` climbs
container edges (at most three hops: task, project, box; log entry, day,
box; or event, run, box) and compares each
parent's jid with the caller's root. `home_of(target)` in `models.jac` makes
the same climb and answers the root it reaches. That gate is also why
the webhook receiver cannot apply a delivery itself: it queues, the tenant
drains (see `services/github/events.jac`).

**An uncaught walker exception returns its message to the browser** as a 500
`EXECUTION_ERROR` (since jac 0.37.18 the traceback goes to the server log
only), and a message can still carry a URL or a config hint. Anything that can fail outside our control (GitHub, a sandbox host) is
caught inside the walker, logged server-side with the operator hint, and
reported as an empty or `{"ok": False, ...}` result; the client shows a plain
"not available right now". See `gh_request` in `services/github/util.jac`.

Watch the container variable inside abilities: in a `Task`/`LogDay` entry
ability `here` is the *task or day*, not the root; the caller's root is
`root`. Getting this wrong silently drops project links rather than
erroring.

**Webhook deliveries never touch a tenant graph from the receiver.**
`GithubEvent` (system identity) checks the `installation.id` against the
`gh_installations` index that `CompleteGithubInstall` writes, drops the App's
own echoes, and inserts the delivery into `gh_deliveries` keyed by GitHub's
delivery id, so a redelivery is a primary-key no-op. `drain_deliveries` runs
in the tenant's session (from `DrainGithubEvents` or the start of
`SyncGithub`), reads only its own installation's rows and only when the index
binds that installation to this root (the workspace that last connected it),
drops items older than the task's last applied `updated_at`, stamps the log
with the event's own time, and applies through the helpers the poll uses.
Neither side calls GitHub. Two write-backs ride on moves, both through
`services/github/util.jac` (not `services/github/github.jac`: that module
imports `tasks`, so `tasks` cannot import it back) and both per repo, off by
default. `sync_issue_state` (`auto_close`): a move that crosses Done closes
the issue (landing) or reopens it (leaving). `sync_step_labels`
(`label_sync`): crossing an arrow with a `github_label` adds it (to the PR
when the arrow carries one and a PR is linked), leaving a step takes the
labels of arrows into it off unless `keep_label`, and the task's
`gh_labels` / `pr_labels` move with each write so the next poll does not read
it as new. Both run in `MoveTask`, `UpdateTask` and the trigger moves
(`landing_tail`), ride on the move's own log line, and never block it; the
receiver drops the App's echo by sender login. An issue reopened on GitHub
does not move its task, a label removed there moves nothing, and titles and
assignees are never written back. A third rides on `CreateTask` (#221,
`open_new_task_issue`, `auto_issue`, one repo a project): a new task opens an
issue as Create issue does (`open_task_issue`), holding the workspace's sync
lease so the schedule cannot import it as a second task, and never blocks the
create: what failed comes back as `TaskView.issue_note`. A repository `AddRepo`
makes new starts with `auto_sync` and `auto_done` on and the three that write to
GitHub off (#291 item 12); one added again keeps its switches.

**No walker a page load calls reaches GitHub.** The poll is
`sync_connected_workspaces` in `services/github/schedule.jac`, a plain `def`
under `@schedule(trigger=ScheduleTrigger.STATIC, interval=SYNC_INTERVAL_SECONDS)`
(300 s; `FLOWLINE_SYNC_INTERVAL_SECONDS` overrides it for the gates, CI
uses 30), registered by its import in `main.jac` like a walker. It runs in
the app workers as the system identity, one worker per tick through the
runtime's `sched:` lease on the Postgres store, takes the
`FLOWLINE_SYNC_MAX_WORKSPACES` (20) rows of the `gh_installations` index whose
pass is oldest (`due_installations`, ordering on `synced_at` and falling back
to `bound_at`, so one slow workspace delays the rest by a tick instead of
blocking them and every workspace comes up within
ceil(workspaces / the cap) ticks; `note_sync_at` stamps every row the tick
takes, including one whose pass failed or whose lease was held elsewhere, or
it would hold the head of the queue), skips a workspace bound inside the last
interval (still being set up on its GitHub page), takes the per-workspace
lease `sync:<root jid>` (`acquire_sync_lease`, `SYNC_LEASE_SECONDS` = 240,
released after the pass) and spawns `SyncGithub(auto=True)` inside a pushed
context on that workspace's root (`Jac.create_j_context(user_root=jid)` +
`push_request_context`; `here` and `root` in the walker are that root, so
`owned()` works unchanged), commits, closes, and logs one `flowline.github`
line per workspace with the counts. A row whose root is gone
(`MissingAnchorError` from `create_j_context`) or holds no connection for
that installation is dropped there (`release_binding`, a delete that names
the root it read); an invalid connection keeps its row for `unsuspend`. Schedule a function, never a walker: a
decorated walker loses its `/walker/` route and logs a spurious error per
fire (seen on 0.37.18). Since 0.37.20 the runtime claims each static tick
once per service (jaseci-labs/jac#9201); the per-workspace lease stays,
since it also keeps the schedule out of a workspace someone is syncing by
hand. `SyncGithub` keeps drain-then-poll: the auto cooldown (1 min quiet,
15 min while deliveries are live, both shorter than never) gates only the
poll, the token is minted only when a poll will run, an invalid connection
reports `invalid` without a call, and a manual sync (`auto=False`) holds the
same lease with owner `manual` so the schedule stays out of a workspace
someone is syncing by hand. A pass that reaches the end of every stream
rewrites the repo's stored open issue and pull request pages
(`gh_repo_lists` in the docs store, keyed by repo jid, kind and state;
`RemoveRepo` drops them); `ListRepoIssues` / `ListRepoPulls` answer page 1
from that store with `synced_at` and `stale` and call GitHub only with
`refresh=True` (the page's Refresh button, and once for a repo with no
stored page yet) or for a later page. The board spawns no `SyncGithub` on
open; it keeps `DrainGithubEvents` on its timers and the manual Sync
button. The webhook gate asserts a board and GitHub page read make no stub
call (the stub records each call's bearer), and that the scheduled pass
syncs a workspace nobody opens; the browser gate asserts a board open
spawns no sync. The webhook gate's own drain checks stay deterministic
because every workspace it drives is inside the grace window or holds the
manual lease, so add a manual `SyncGithub` after a new workspace's connect
if a section grows past one interval.

### The MCP server: walkers that run for no caller

`POST /mcp` (`services/mcp/server.jac`, a `def:pub` at its own path like the
webhook receiver) lets an outside AI client work a workspace through ten
tools (`services/mcp/tools.jac`): five that read and five that write tasks,
none that deletes. Each tool spawns an existing walker on the workspace's
root and shapes its report, so a tool obeys the entry rules, the log and the
tallies with no code of its own. `update_task` reads the task and sends every
field back, because `UpdateTask` overwrites every field.

- **The caller is an access token, not an account.** `CreateAccessToken`
  (`services/mcp/tokens.jac`, `:prot`) reports the token once; only its
  SHA-256 digest is kept, as an `AccessToken` row under `root.shared`
  (`services/sharedindex`) naming the workspace's root and a scope, `read` or
  `write`. The route has no `root`: it finds the row by digest, then the root
  by `workspace_root`. The runtime refuses an access token on a `:prot`
  endpoint, and the route refuses a session's token.
- **A walker an MCP tool spawns must not read `root`.** In a call with no
  signed-in caller `root` raises. `here` is right in a `Root` ability; an
  ability on a task, a project or a box reads its workspace with
  `home_of(here)` (`models.jac`). `ListTasks`, `CreateTask`, `UpdateTask`,
  `MoveTask`, `SetChecklistItem` and `GetFlowLine` were moved to it; the other
  walkers still read `root`, so move one over before giving it a tool. The
  MCP gate runs every tool with no session, which is what catches a miss.
- **A writing tool lets an exception out; a reading tool catches it.** The
  runtime keeps nothing of a call that raises, so a write that failed halfway
  is undone and the client gets a `500`. Catching it in the route would keep
  the half.
- **Two protocol shapes on one route**, picked by `MCP-Protocol-Version`:
  the stateless 2026-07-28 revision (`server/discover`, required `Mcp-Method`
  and `Mcp-Name` headers and `_meta`, `resultType` on results) and the older
  `initialize` handshake, with no session id issued. `tools/list` is the
  token's own: a `read` token is listed the reading tools only.
- **A new writing tool needs a `task_id`, or a place in `NOT_IN_A_RUN`**: that id is
  what holds a coding run to its own task.
- **Limits**: 120 calls a minute a token (`consume_limit`, counted in each
  instance's memory), 20 tokens a workspace, a 1 MiB body. An `Origin` that
  is neither the app's own nor in `FLOWLINE_MCP_ORIGINS` is refused.
- A new tool is an entry in `tool_list` (its schema is also what validates
  the arguments), a `tool_<name>` function, a line in `run_tool`, a row in
  `docs/content/api/mcp.md` and checks in `tests/smoke/mcp_gate.py`,
  the isolation ones included.

### Client

File-based routing, one file a route, flat under `pages/`:

| Path | File | Access |
| --- | --- | --- |
| `/` | `pages/index.jac` | public landing page |
| `/login` | `pages/login.jac` | public; `?mode=signup` opens the signup tab |
| `/flowlines`, `/board`, `/roadmap`, `/overview`, `/ai`, `/workspace`, `/setup` | `pages/<name>.jac` | signed in: the layout sends anyone else to `/login` |
| `/agent` | `pages/agent.jac` | an old link to an agent's canvas: sends to `/ai` |
| `/github` | `pages/github.jac` | the GitHub App's callback and setup URL: the Overview with the Settings window open on GitHub |

- **`/` sells only what ships** (#199): `components/landing/` draws the hero beside a
  picture of the board (`BoardShot` from md up, `PhoneShot` below, both from
  `shotData`: step headers with their owner and no Role column, an AI chip in the AI
  cell), three promises (`FeatureCards`, `#product`), How it works (`#how`) and
  the questions (`Faq`, `#faq`); the header's `SECTIONS` name those three. A new
  capability changes the copy when it lands, never before.
- **`pages/layout.jac` is path-aware**: app chrome renders only for
  authenticated, non-public paths (`PUBLIC_PATHS`), otherwise the landing page
  would show two navs. The chrome lives in `components/chrome/`:
  a left sidebar at lg (1024px) and up, a material (`.material-sidebar`): at its top the
  workspace menu (`WorkspaceMenu`, the workspace's name as its trigger: the email inside,
  Settings ⌘,, an Appearance submenu, Help and docs, Keyboard shortcuts, What's new with
  `APP_VERSION` (`constants.jac`, moved with `jac.toml`'s version at a release; #291 item
  7) and Sign out; there is no account card, R11), then
  search, Overview, Agents, the Projects list, and at its foot the Settings gear. Below lg
  a 48px header (`--phone-bar`) over a four-tab bar (Overview, Project, Chat, More, which
  opens Settings as a sheet titled More, with Agents and Help and docs above it,
  `MoreTop`, #291 item 8); the header opens the same workspace menu, and outside a project its
  title shows only once the page's h1 has scrolled under it (R6). On a project page that header holds the project's
  name and picker (`PhoneProject`) and, on the board, New task. **A project's views are tabs, not sidebar pages:** Board, Flow line and
  Roadmap share `components/common/ProjectHead` (the project's name, which is the
  picker, and the tabs, each a route). On the board and the roadmap it is
  `lined`: its children are `LineBar`, the step line, in a strip under the header
  that stays pinned (`.line-strip`, `--line-h` tall). Below lg `LineBar` draws
  `StepStrip` there instead, 20px under the phone's header: a thin load track a step,
  which a tap opens as a menu of the steps; a press in the 24px under it that lands on
  no control opens it too, so it answers for 44. From lg up a step is a `LineStep`: its count, a track filled with its
  share of the busiest step, and a click that scrolls to its group
  (`[data-step]`). The line marks the step in view (`stepInView`), read off each
  group's `scroll-margin-top`, which is the height of what is pinned above the
  list: a new pinned bar on either page must be added to that margin, or a jump
  lands under it and the mark runs early. `NAV_PAGES` in
  `CommandPalette.jac` still lists every page, for the palette and the phone's
  title. **The chat** (#197, `components/chat/ChatDock`, `lib/chat`) is mounted
  once: a 360px docked column at 1280px and up, a sheet below. From lg up
  `ChatButton` is the last item of every page's header, at its top right (#216:
  no button floats over the page): it, the phone's Chat tab and ⌘/ toggle it, and
  the button is pressed while it is open (`flipChat`, and the layout's
  `tellChatShown`). The palette's "Ask the chat" (`openChat(text)`, the
  `flowline:chat` event) opens it with the composer filled in and sends nothing.
  The Overview has no standup button (#216): a fresh chat offers three questions
  (`SUGGESTIONS` in `ChatLog`, "Write today's standup" the last), each filling the
  composer and sending nothing, and its head names no model, which the history's
  foot does (R22); the message box grows (`GrowText`, Shift+Enter for a new line, #273)
  with the repository a chip under its text (`data-chat-repo`). It polls `ListChatEvents` every 1.5s while a chat is open,
  shows `Waiting` ("Starting the agent", then what it is doing, and Stop, which is
  `StopChat`), and keeps the open chat's id in this browser (`CHAT_KEY`, one of the
  session keys). Ask, its proposals, voice input and `services/assistant` went with
  it.
  `/setup` gets only the setup bar (mark and Sign out).
- **Setup is four steps** (#291 item 10, `pages/setup`, `components/setup/`,
  `lib/setup`): Workspace (seeds the line), GitHub, Agents and Tests, each one
  skippable, the step in `?step=`. The App's callback stays `/github`: the GitHub
  step sets `INSTALL_BACK` in session storage before the redirect, the layout's
  `backToSetup` sends `/github?...` on to `/setup?step=github&...`, and
  `installFromAddress` finishes the install once (a module promise, as the GitHub
  section does). The Tests step saves on the agent `GuideView.tests_agent` names.
- **Getting started** (#291 item 11, `components/chrome/GettingStarted` in the
  sidebar, `lib/guide`): eight items, each ticked by what is true in the workspace
  (`guideItems`), never by a click. What the view cannot say is
  `WorkspaceView.guide` (`GuideView`, `guide_view`), and `NoteGuide` keeps `line`,
  `hide` and `show` on the `Organization`. A note patches the cached view
  (`rememberGuide`) and never refetches it: the browser gate counts `GetWorkspace`.
- **Settings is a window, every setting one section at a time** (R13,
  `components/settings/`, `lib/settings`): the layout mounts `SettingsWindow` once, a
  centred window from md up (the section list on the sidebar's colour, the section on
  the page's) and below md a full-screen sheet in the iOS Settings pattern. ⌘,, the
  sidebar's gear, the workspace menu, the phone's More tab and ⌘K's "Settings ›" rows
  open it, all through `openSettings(section, ask)` (`SETTINGS_EVENT`), which changes no
  address; a path change closes it. The ask `new` on Projects opens no window: the layout
  answers it with its one New project dialog (`components/projects/NewProject`) over the
  page, which every door uses (the sidebar's +, ⌘K, Settings › Projects, and each "Add a
  project" link, `NEW_PROJECT_LINK`), and a saved project opens on the board (#291 item
  9). Every way of signing out is `signOut` in `lib/session`, so the sign-in page says
  "You signed out" and not that the session expired (#291 item 1). Its sections (`SETTINGS_SECTIONS`) are General (the
  organization's name), Projects, Flow line & roles (read only, #193: each role and the
  steps it owns beside a "Set by Flowline" lock, R9; there is no People section), GitHub
  (the connection, and each repository's issues: its switches are on its project's
  Settings tab, below), MCP (the access tokens an AI client connects with: `McpSection`, which shows a new
  token once, in `McpTokenDialog`), Appearance and Account. Only the chosen section is
  mounted, so GitHub starts only when opened. The window has no Chat button: ⌘/ opens the
  chat over it as a sheet. `/workspace?tab=<section>` and `/github` draw the Overview with
  the window open on the section the address names (`askedSettings`; `OLD_TABS` maps
  organization and people to General, preferences to Appearance; `MOVED_TABS`, ai, key
  and models, go to `/ai?tab=settings`), and closing it there goes back, or to
  `/overview`. A plain click on a link to either
  address opens the window instead (`settingsLink`, the layout's capture-phase
  listener), so the page under it stays.
  A section is a `SectionPanel`: its title and one line of help above one white
  group of rows, and what adds a row is the group's last row, `AddRow` (#81).
  `SettingsPane` loads one `GetWorkspace` and hands the Projects and Roles
  sections their lists as props (open counts are the projects' own
  tallies), so a jump between sections is not a request; a section's write
  calls `forgetWorkspace()` and awaits the pane's `loadAll` (`onChanged`)
  rather than refetching a list of its own. `GithubSection` finishes an install
  round trip from `/github` and writes `/workspace?tab=github` only on one of those
  addresses (`onSettingsAddress`); its own list view rides in `?view=`.
  Settings › Projects is a list (`ProjectTable`) whose row opens the project's own
  **Settings tab** (#291 item 13): `/project` (`pages/project.jac`, `?id=` picks the
  project and is dropped), the fourth of `ProjectHead`'s views. It holds the project's
  Repositories (`ProjectRepoGroup`: Make main, Remove, Link a repository through
  `RepoPicker`), each repository's switches From GitHub and To GitHub (`RepoSwitches`,
  writes in `lib/repos`), Agents on this project (`OnItsOwn`), its name and Archive
  (`ProjectBasics`, `ProjectArchive`), and Ready for agents beside them.
  **Ready for agents** (`lib/ready`: `readyItems`, `openReady`; drawn by
  `components/ai/ReadyList`) ticks what a run needs from the workspace view: a key that
  was not refused, a sandbox host, GitHub, a repository per project (the project tab
  asks for its own and for Contents write), and the test command when the line has an
  edit step. A row that is not done carries the button that goes to it.
  **`/ai` is everything about the agents** (`pages/ai.jac`, `components/ai/`): one
  bar at the top (`AiState`, #222: the coding agent they run on, or the one reason nothing
  does, with the model, the key by its last four characters and the button that puts it
  right, Change agent while they run;
  `agentsState` in `lib/agents` picks the state and `agentsWords` holds every word of it,
  the line over the roles included), or, until they are started, `StartCard` in its
  place (Claude or Codex, the key field or the saved key, what it means and Start agents),
  then once
  `CameOnNote`, then its views (below). The roles' AI responsibilities, their table and the
  review service's status went with #195.
- **`/ai` is titled Agents and has three views** (`?tab=agents|activity|settings`, the
  old `runs` opens Activity, and `key` or `models` open Settings; a segmented control in
  the header): Agents (`components/agents/AgentsPanel`, #222: `RoleList`, a
  row a role with the steps it wakes on, beside `SkillPane`, the picked
  role's skill file) and Activity (`RunList`, the workspace's
  runs from `ListAgentRuns`, polled while one is open). The panel answers its own width
  (`@min-[44rem]`): in less, on a phone or beside the docked chat, it shows one of the
  two and Agents goes back. **Choosing a coding agent** is `ChooseAgent` with `ChooseForm`
  (a dialog, a bottom sheet on a phone): from the bar for every role, from `SkillHead`'s
  "Use another agent for this role" for one, sent as one `UseAgent`; a role off the main
  agent says so in its row (`RoleAgent`, with its key's trouble). `SkillHead` holds the
  coding agent and model (`modelShort`: "Sonnet 5.5", "GPT-6.2 Sol"),
  Edit, then Done, or Discard and Save once a word differs; `SkillMenu` replaces the file
  with a `.md`, downloads it and goes back to Flowline's version, and only Save sends
  anything. An edit in hand (`DRAFTS`) is the module's, so it is kept while another page
  is open. **`SaveAgent` writes every field it is sent**, so the page saves through
  `saveAgentEdits` (`lib/agents`): it reads the agent again and sends only its own
  change over it, so a page that saves second keeps the other's edit. The canvas, the
  table and the edit sheet went in #222, and `/agent` only sends an old link to `/ai`.
  **Agents › Settings** (#291 item 14, `components/ai/AgentSettings`) holds the coding
  agent (Change opens `ChooseAgent`), a key row for each maker (`AiKeyRow`), the daily
  limit (`AiLimitRow`), What is sent (`AiSentRow`) and Ready for agents; there is no
  Settings › AI. Every Add key button (the start card, the chat's key note, Change
  agent's form, a Ready row) goes through `openAgentKey(provider)` in `lib/ready`: on
  `/ai` it sends `AGENT_KEY_EVENT`, elsewhere it opens `/ai?tab=settings&key=<maker>`,
  and that row opens with its field (`opened`). **Pause all agents** in the header is
  `PauseAgents` (`AgentRuns.paused`, read into `AiSettings.paused`): the coding lane
  claims nothing while it is set (`paused_here`, beside `FLOWLINE_AGENTS_PAUSED`), a run
  already going finishes, the chat is not paused, and the bar says "paused" with Resume.
  The sidebar and the palette call the page Agents.
  Elsewhere: Settings' Flow line & roles section has an Agent column (`RoleView.agent_id`,
  `agent_on`, "Agent on" or "Not started"), the flow line's step panel names the agent
  that works there (`StepAiCard`; a step itself carries no agent chip, on any page, since
  each would say the same), the Overview an "Agents this week" panel (`components/dashboard/
  AgentsWeek`, drawn only while an agent ran this week) and a board row's AI cell
  is a dashed teal "Coding" chip (`.ai-chip`) while its task's `ai_state` is `coding`, and
  "Asking" while its run waits for a person.
  `node` and `test` are Jac keywords: neither can name a parameter or an ability.
- Pages are **thin stateful shells**: they own `has` state and handlers (bodies
  in `.impl.jac` annexes under `pages/(auth)/impl/`) and compose presentational
  components from `components/<area>/` (`chrome`, `board`, `roadmap`,
  `dashboard` for the Overview, `flowlines`, `workspace`, `github`, `roster`,
  `projects`, `chat`, `auth`, `landing`, `common`). **A component is at
  most 100 lines**: split into small files rather than growing one.
- Form-heavy dialogs take a `dict` plus one `onField(key, value)` callback
  rather than a dozen props.
- **`components/ui/`** is jac-shadcn: import only, never edit. When a
  registry component ships broken, keep the fixed copy under a name
  `jac install --shadcn <name>` cannot write to, or the next install
  silently restores the bug: `toaster.jac` (not `sonner.jac`). The
  Checkbox once needed the same treatment (`tickbox.jac`, for a stray
  `# noqa` text node); the registry copy at jac 0.34.14 is clean, so
  `checkbox.jac` is imported directly again.
- **A list paints after its first page; the rest lands behind it.** The
  board's first load (`loadBoard`, `paintPages`) shows page 1 of
  `BoardSnapshot` and appends the pages behind it (the working set is one
  `sort_order` run, so a later page lands under the rows on screen; the
  newest load owns the state through `loadReqRef`); a refetch keeps its
  rows until the whole set is in.
- **A page fires the workspace read beside its own data, never after it.**
  `lib/workspace.jac` `loadWorkspace()` answers a dict keyed like
  `WorkspaceView` plus `ok` from its minute-long cache, or spawns
  `GetWorkspace` (the empty shape on failure, so a page keeps its own
  failed-load handling). Every page other than the
  board calls it as `loadShared` together with its own walker
  (`w.Promise.all(jobs)`), and no page awaits more than two calls in
  sequence on mount; only the GitHub section has a dependent third (the
  issue list once the repo is known). A refetch of one list after a save may still
  call that list's walker. Its two helpers are pinned `"client"` in
  `jac.toml`, like `lib/utils`.
- **`lib/session.jac`** wraps `/user/me` (the runtime exports no helper)
  and reads it once per page load: `fetchMe` keeps the in-flight promise and
  the answer in module state, `fetchProfile` / `fetchOrgName` and the
  layout's `loadMe` go through it, and `patchProfile` or `forgetSession`
  drops it. `jacIsLoggedIn()` only sees that a token is stored, so a 401
  from `/user/me` ends the session (`forgetSession` + `jacLogout`, keeping
  the `flowline_session` marker for the login page's "expired" note), and
  `/login` and the landing page ask `checkSession()` before trusting a
  token; the board sends a visitor to `/setup` only while signed in.
  **`lib/dates.jac`** owns the calendar rules (`todayIso`, `daysUntil`,
  `dueTone`, `dueLabel`): the board row, the step header and the overview
  all derive "overdue" from it, so change it there or nowhere.
- **`components/common/`** holds the shared bits: `KindGlyph.jac` (a step kind as a glyph), `StepName.jac` (a
  step's swatch plus name), `StepBadge.jac` (a step as a solid pill, plus
  `stepWash` / `stepInk` / `stepSolid` class helpers), `ProjectLine.jac`
  (the project picker above a scoped page's title), `CommandPalette.jac`
  (⌘K), `ErrorNote`, `LoadFailed`, `glyphs`, `Markdown`.
- **A strip that scrolls sideways is a `.scroll-strip`** (`styles/global.css`)
  watched by `lib/strip`: `watchStrip` writes `data-more` for the sides that
  hold more, which the CSS fades, and `showItem` brings an item clear of the
  fade. The step line is the one (#102); the flow line's line view fades its cut
  side the same way (`.line-fade`, R18).
- **A failed load says which kind of failure it was.** A page's load
  handler keeps `failureOf(e)` (`lib/failure.jac`: `offline`, `unreachable`,
  `server`, `refused`, `page`, read off the runtime's `RemoteError` class)
  beside its failed flag and passes it to `LoadFailed` or `StaleDataStrip`
  as `kind`. The panel picks the sentence, retries by itself on reconnect
  when offline, checks the session on a refusal, and offers another page
  only when this page is the problem. A new page with a load does the
  same; `loadWorkspace()`'s empty shape carries the kind as `why`.
- **A card is white on the canvas, and grey is a well.** `bg-card` and
  `.surface` are `--bg-elevated` with a hairline, and so are a dialog, the task
  sheet and the chat. `--bg-surface` (`bg-muted`) is for a table's head, a track or
  an inset group, never a card (#89).
- **The visual system lives in `styles/global.css`.** One token layer
  (`--bg-*`, `--text-*`, `--border-*`, `--accent`, `--action`, `--danger`, `--ai`,
  `--status-*`, `--project-*`, both themes) with the shadcn
  names aliased onto it, so `components/ui/` follows unedited. Geist for UI,
  Geist Mono only for data (`brand/` still draws the og image in Archivo and
  Plex). The accent is for the logo, checked controls and the focus halo
  (`--focus-halo`, 3 px outside a field whose border keeps its colour) only; the
  primary button is ink (`--action`, inverted in the dark theme), High priority is
  ink and a late date is red beside `ClockIcon` (R1, R2). Pinned bars, the sidebar,
  popovers and menus are a material (`.material`, `.material-sidebar`: the colour at
  72% with a blur, R19), and floating layers share one layered `--shadow-float`
  (R16). Below lg every control answers for 44px (`--tap`), by padding nobody
  sees: the rule is in `.claude/rules/ui.md`. Toolbar controls are 28px with one solid
  border, and every control that draws a box is 28, 32 or 40px tall from lg up (#88: the gate's
  `control_heights_once` measures it); radius steps by role (4 kbd, 6 controls and rows, 8 menus, 12
  dialogs), and only avatars, dots, progress bars and the roadmap's Today pill are round. Shared classes (`.page-title`, `.meta`, `.num`, `.toolbar`,
  `.toolbar-filter`, `.data-table`, `.step-swatch` ...) are defined there;
  the two that dress registry primitives sit outside `@layer` so they beat
  the primitives' utilities. Nothing renders below 12px, labels are
  sentence case, and only floating layers cast a shadow. Type is six sizes
  named by role (`text-meta` 12, `text-ui` 13, `text-reading` 15, `text-section`
  17, `text-page` 22, `text-display` 34), each with its line height:
  `tests/smoke/scale_check.py`, a step of CI's `check` job, refuses a bracket
  size or a Tailwind size name in our own sources, and `cn` in `lib/utils` is
  told the six, since unnamed it reads `text-ui` as a colour. The same script
  is the spacing ratchet (#87): gap and padding classes off 4, 8, 12, 16, 24, 32
  and 48 px are counted against `SPACE_BASELINE` in it, which a fold lowers.
- **Dashed teal means AI, and nothing else does.** `--ai` shows only on the AI
  mark (`components/common/AiMark`, a dashed ring that turns while a run works),
  `.ai-chip` and `.ai-card`. Dashed means AI drew it or is working on it and a
  person has not settled it: a run in flight, the chat's mark while it answers.
  Settled work is an ordinary solid surface (`ai-chip-settled`).
- **A step's colour is information, not decoration.** It shows only on
  the 14px status icon (whose shape carries the kind): no washes, solid
  pills or tinted bands. `--step-<key>` in `styles/global.css` for both
  palettes; the tables in `components/flowlines/kinds.jac` only name them
  (`bg-step-sky`). A new colour key needs a token in both palettes, and its
  key is what persists (`rose` renders orchid, clear of the andon red).
- **One task sheet everywhere.** `components/board/TaskDialog` is a right-side
  sheet for an existing task (route breadcrumb, Move menu, a 22 px title edited in
  place, properties, the AI runs, notes, checklist, and "Travel" from
  `ListLogEntries` with `task_id`). It reads as the task, not a form (R14): Step with
  the owner role beside it ("step N of M" is its tooltip), Due with how late it is,
  Priority and any field with a value; an empty one is a chip that reveals its row
  (`OPTIONAL_FIELDS`). Change project is an item of the ••• menu. Notes are Markdown
  until focused, then a borderless field that grows (`GrowText`), and the checklist
  adds in its own last row (`ChecklistAdd`), where Enter opens the next item. The foot
  with Save appears only once a field differs from how the sheet opened. A new
  task is `NewTaskDialog`, a short centred dialog the board alone opens; only the
  board passes `beside`: where `<main>` is at least 1056 px wide (`DOCK_MIN`: a 1280 px
  window, or 1640 px with the chat docked) the sheet docks as a full-height pane with no
  scrim, the board keeps `--task-pane` free for it (`onDock`, `paneDocked`) and its
  rows reflow, down to title and Due under 620 px of board (`--row-cols-lean`); in
  less room it covers the board at full height behind a scrim. Clicking a step on the flow line
  page docks `StepTasksPanel` beside the diagram, or floats it over the diagram where the canvas would keep under 600 px (a bottom sheet on
  phones), and a row opens the sheet on the same form dict and the same
  `UpdateTask` / `DeleteTask` walkers the board drives it with. `/roadmap`
  opens it from a bar. **`UpdateTask` overwrites every field**, so each page
  that opens the sheet must carry `start_date` in its form and pass it on
  save, or a save clears it.
  **Delete task asks first** (`components/board/sheet/DeleteTaskDialog`, a
  `ConfirmDialog`): `DeleteTask` removes the node and nothing brings it back,
  so the menu item only records the ask, the sheet opens the question once the
  menu has closed, and a page's `onDelete` runs only on a confirmed delete.
  **The sheet loads the open task's `TaskView` itself** (`GetTask` in its
  entry ability, since a list row carries no notes or checklist items): the
  checklist stays in the sheet's own state, the notes go to the page's form
  through `onLoaded` (the page seeds `"notes": ""` on open and the board
  rebases `baseForm` too, so the load never reads as an edit), and Save
  stays off until the view lands, or it would write empty notes over the
  real ones.
- **A run in the sheet is a card, and a coding run opens.** `AgentRuns` polls
  `ListRuns` every 5 s while one is open and draws a review (`AgentRunRow`) or, where the run has
  a `kind`, `components/board/run/CodingRun`, whose head opens `RunPanel`: the facts, the plan, then
  steps and messages (`timeline` in `lib/runs`). The panel has no timer: it reads
  `ListRunEvents` after the last number it holds, only when the run's `seq` moved. An agent's text
  is drawn through `Markdown`, which runs no HTML. **A waiting run's ask is drawn in the card**,
  open or closed (`AskCard`, #230): the step, `AskDiff` (the diff or the whole command in a well
  that scrolls inside itself) and the agent's own options under Flowline's words (`answerWord`),
  sent by `answerAsk` in `lib/runs`. It is a part of the run's dashed card under a hairline,
  never a second dashed card, and neither option is the ink button. `AgentRuns` calls
  `onSettled` on any change of a run's status, so the row's chip follows a run that starts or
  stops waiting. A run's line says whether it may change files from `AgentRun.may_edit`, kept
  at the claim; "It cannot change files" is true only where it is false.
- **A task's checklist is not part of the form.** `Task.checklist` is written
  only by `AddChecklistItem` / `SetChecklistItem` / `RemoveChecklistItem`,
  each applied at once from `components/board/Checklist.jac`, so a sheet
  save (`UpdateTask` overwrites every field it is sent) cannot clobber it. A
  page that opens `TaskDialog` passes `taskId`, `onLoaded` and an
  `onChecklist` that swaps the reported view into its rows (its
  `checklist_done` / `checklist_total` are what the row shows).
- **The board polls, it does not react to focus.** `BoardSnapshot` every
  `POLL_MS` (60 s); a tab return refetches only when the snapshot on screen
  is older than that; `DrainGithubEvents` every `DRAIN_MS` (20 s) only while
  `webhook_live` (the workspace view: a delivery inside the server's
  `LIVE_WINDOW_MINUTES`, or a drain that just landed rows), otherwise once
  per poll ahead of the refresh. It never spawns `SyncGithub` on open: the
  server schedule polls (see the GitHub section above).
- **The board's filters live on the account.** `SetBoardFilters` saves
  them 800 ms after a change (and on unmount); `BoardSnapshot` with
  `with_workspace` carries them back, and the board takes them on its first
  load only, so a later `loadAll` never reverts a change in flight. A
  stored dict keeps only the keys set away from their default
  (`BOARD_FILTERS` in `constants.jac`), so a new board filter needs a key
  there plus a line in `boardFilters`, `adoptFilters` and `filterSummary`
  (`lib/filters.jac`), or it neither saves nor restores. `lib/filters` also
  keeps this browser's copy for the first frame. The board's title search
  is never saved, and neither is a facet typed into it (`role:architect`,
  `readQuery` in `lib/facets`). What a row counts as under a facet is
  `rowHas` there (a row's role is passed in: the page keeps it in `roleOfRow`,
  the owner of the row's step through `stepRole(columnKeyOf(t))`, so it is
  never stored and a filter by role is the browser's alone): the row filter and the Filter popover's counts both ask
  it, so a new filter needs a case in it, its listed words in
  `FILTER_CHOICES` (`services/filters`) and a facet in `FilterBar`.
- **Named filter sets are the board's.** `components/common/FilterSets.jac`
  is the menu beside the board's filters; `FILTER_SET_PAGES` is
  `["board"]`, a set's keys come from `FILTER_TABLES` in `constants.jac`,
  and the server drops any other key.
- **The board is the flow line's steps, stacked.** `components/board/`:
  `FilterBar` (one Filter popover, every facet a list with counts, active
  filters as chips, then Display and search; from md up it is drawn in
  `ProjectHead` through its `tools` prop, `place="head"`, on a row of its own under
  the tabs at every width (#291 item 6), and the toolbar has no count line), `StepGroup` (a `StepHeader` naming its step, its count and the
  step's owner role, `data-step-owner`, "Anyone" for a step anyone holds, then its rows; a drop
  on the group moves the task there (`StepDrop`), and Done folds by default and pages
  its older history through `OlderDone`; the header has no fill, only a hairline,
  names its step as a section title (17 px) and indents its rows 24 px, under
  the step's icon (#214),
  and sticks under the step line and the column heads (below lg under the step strip,
  which names no step); a step that shows nothing is its header alone (#211: a
  count of 0, no chevron, still a drop target), which the page decides through
  `groupFold`, and
  a board with no task at all leads with `FirstTask`), `TaskLine` (a row: `RowShell`,
  a list item for click, M and drag-beside, whose controls are siblings: the title button in
  `TaskTitle` (`data-task-open`, what code focuses) and the arrow; then `TaskCells` from
  lg up on the `ROW_COLUMNS` grid under `ColumnHeads`, or `TaskMetaLine`
  below lg (one line of facts under the title: every row there is 64px, #101), and `RowMove`, the step menu, mounted only while open). A row is quiet at rest:
  from lg up its arrow (`.row-move`) shows on hover, on keyboard focus and while its menu is open, and always
  where the pointer cannot hover; below lg a row is swiped left for Move and Done
  (`RowSwipe`, the numbers in `swipeMath`) and held for the step menu, and its arrow is
  clipped to a pixel, the menu's anchor and the screen reader's button (R21). A checklist is
  `ChecklistCount` (the ring beside its count), and a late date carries `ClockIcon`. A row has
  no Role cell (R3): its step's header names the owner, and `roleOf` in `TaskCells` is only
  the page's `roleOfRow` for the role filter.
  Tailwind only sees class names written out whole in source, so a
  responsive variant is its own literal (`ROW_COLUMNS`), never built by
  string replacement. The rows answer the room they have, not the window: under
  860px of board (the chat docked at 1280 to 1500, or a small window) `.board-rows`
  drops the GitHub column through `--row-cols-tight`. A column with nothing to show stays away
  too: the page marks `.board-rows` `data-github="off"` or `data-ai="off"` while no loaded row has
  a value and the integration is off (`githubColumn`, `aiColumn` in `TaskCells`), and the CSS drops
  the head, the cells and the track together (`--row-cols-plain`, `--row-cols-bare`); a new cell in
  either column needs its `data-col`. The grid's widths are the `--row-cols` variable
  (default in `styles/global.css`); `ColumnHeads` lets the user resize the
  three data columns (Due, GitHub, AI; a High flag and the checklist
  count sit beside the title) (a double-click fits one to the cells tagged
  `data-col`, the Display menu resets) and keeps them in this browser
  (`columnWidths.jac`, whose key is `-v4` since the Role column went, R3). The title's track stops at `--row-title` (40rem) and the spare room
  trails the row (the last track is `minmax(40px, 1fr)`), so Due stays beside the
  title on a wide screen; in a narrow board the title gives way first, as before.
- **Board deep links**: `/board?task=<id>` opens a task, `/board?new=1` the
  new-task sheet (setup lands there after applying the flow line); an already
  mounted board listens for `flowline:open-task` / `flowline:new-task` instead
  (the palette uses both paths).
- **A move on the board travels.** `moveTo` calls `travel` (`lib/motion`) before
  its optimistic write, so a drag, the M menu, the sheet's Move, "Mark done" and
  Undo all animate alike: the row springs from where it was to where it lands,
  or a copy of it slides toward a step that is out of view or draws no rows
  (Done, closed) and that step flashes in the line bar. Nothing runs under
  reduced motion. The time and the curves are the motion tokens in
  `styles/global.css` (`--motion-*`, `--ease-*`), which also time every dialog's,
  sheet's and menu's entrance (R16) (#94). A new way to move a task goes through
  `moveTo`, or it jumps. Opening a task flies the row's title onto the sheet's
  (`flyTitle`, from the board's `showTask`, which every way of opening a task goes
  through) on `--motion-sheet` and `--ease-sheet`, never under reduced motion; a new
  way to open a task goes through `showTask` (R20).
- **A log line names no person** (#194, the field went in #199): a move line
  names the step's owner role instead (`owner_tail`: `Moved to Ready ·
  Product Engineer`).
- **`brand/logo.jac`** generates every logo variant into `assets/brand/` and
  **`brand/social.jac`** draws `og-image.png` (fonts from `node_modules`, so
  `jac install` first); edit the generators, not their output. Reference brand
  assets as **`/static/...`**, not `/assets/...`: Vite owns `/assets/*` at
  build time.

### Deploy sizing

**This section describes the jaclang deployment (jac-scale, jachammer). None
of it has been carried to exojac**: `jac.toml` has no `[apps]`, `[scale]` or
`[serve]` tables now, and the review service runs inside the one program.

Two apps: `[apps.flowline]` (`kind = "web-app"`, `entry-point = "main"`) and
`[apps.pr_review]` (`kind = "service"`, `entry-point = "review.service"`), so
a deploy runs three Deployments (gateway, `flowline`, `pr-review`); an
`[apps]` table forbids `kind`/`entry-point` under `[project]`. The web app
pod is sized in `[scale.kubernetes]` (`cpu_request`, `cpu_limit`,
`memory_request`, `memory_limit`), the gateway in `[scale.gateway]`, the
review pod in `[apps.pr_review.scale]` (with `rpc_timeout = 300`: a bridged
call's default 10 s would cut every review short). On jac 0.37.7 an `[apps]`
table made the deploy skip the client bundle (flowline-dev went API-only on
2026-09-08, PR #176); 0.37.11+ builds it, and the deploy gate checks the dry
run says so. Locally a plain `jac run` loads the review service into the web
app's process; `jac run flowline --fleet` runs it apart, logging to
`.jac/logs/<app>.log`. The web app reaches it through `def:protect`
functions it awaits (a bridged walker's reports join the caller's when
colocated, so functions, not walkers); a call with no user behind it carries
`JAC_BRIDGE_TOKEN` and runs as `__bridge__`, which owns no workspace, so the
service never reads or writes a tenant graph. **The token is a pod's start
-time env**: `[scale.secrets]` declares it, it must be set before the deploy
that ships the service, and a change needs a deploy of new source (a redeploy
of unchanged source keeps the pods; jachammer test project, 2026-10-14). The
outbox (un-awaited cross-app spawns) is not used: with more than one worker
process it never delivers (jaseci-labs/jac#9881). The worker count is fixed:
`[serve.workers] count = "2"` becomes `JAC_SERVE_WORKERS=2`
on every pod (the gateway and the review pod have no override of their own);
keep it equal to the cores in `cpu_limit` (#140). Never write `"auto"`
there: the manifest builder resolves it on the deploying machine, not in
the pod (this Mac renders 10). The HPA scales on memory too (80% of the
request), so a request below the idle footprint pins the deployment at
`max_replicas`. **The gateway gets an HPA of its own** with the same
`[scale.kubernetes]` bounds unless `[scale.gateway.hpa]` sets them (it does:
1 to 2); four gateway pods on dev (2026-09-14) were that inheritance plus a
512Mi request sized for one worker while `[serve.workers]` gives the gateway
two. `[scale.monitoring]` and `[scale.gateway.logs]` stay off: jachammer
refuses a deploy that turns on monitoring, logs or tracing of its own, and
each would add a per-node DaemonSet (node-exporter, Alloy) to the shared
cluster. The monitoring switch also gates `/metrics`, so a deployed pod
serves none; the deploy gate checks the gateway range.
The dry-run command above renders the manifests locally
once `bundle_storage_class` is set to any name (a placeholder for the RWX
check that a real deploy satisfies on the platform); `tests/smoke/
deploy_gate.py` asserts its transcript in CI.

**`[apps.flowline] entry-point` is the dotted module name, `main`.** jac 0.37.12+
refuses `"main.jac"` on load. The jachammer deploy manager used to check the
key as a file path, so between the pin bump and the platform's 2026-09-14
release the line had to be omitted entirely (jaseci-labs/jacBuilder#1806,
fixed by its #1808); the platform now resolves either spelling to the file.

## Jac gotchas that have already cost real debugging time

These were met on jaclang (0.34 to 0.38). Each is kept because the code still
carries its defence; none has been checked again on exojac except where "What
the move to exojac changed" above says otherwise, so test before relying on
one.

- **A computed key does not survive a dict-literal spread.** `{**form, key: v}`
  compiles to JS `{...form, key: v}`, a *literal* `"key"` property, so bound
  inputs freeze. Use `updated = {**form}; updated[key] = v; form = updated;`.
- **Never name a module after an npm package it imports.**
  `components/ui/sonner.jac` importing `"sonner"` resolved to itself → infinite
  React mount loop that pinned the main thread. It lives in `toaster.jac`.
- **No Python imports in modules the client imports types from.** A stray
  `import datetime` in `models.jac` dragged `@jac/wasm_host` into the browser
  bundle and broke the build; that helper lives in `services/util.jac`.
- **Elements directly inside `{if …}` slots need explicit `key` props.**
- **`xs and xs[0].field` is not a safe guard.** A bare `and` compiles to a
  JS `&&`, and an empty array is truthy in JS, so the guard passes and the
  index throws at render time. Guard with `len(xs) > 0`. (A plain
  `xs[0] if xs else ...` ternary does get the truthiness helper; only the
  `and` form loses it.)
- **`jac check` does not catch a missing import inside a walker.** A `glob`
  or edge name that was never imported (`STATUS_KIND`, `ForProject`) still
  type-checks clean, then raises `name '...' is not defined` at request time
  and 500s the walker. Only running the endpoint finds it, which is what the
  API gate suite is for. The same goes for a name a release dropped from a
  runtime module: `open_docs_store` left `jaclang.server.shared_store` in
  0.37.21 (jaseci-labs/jac#9241), every file still type-checked, and only
  `jac run` reported it. Boot the app after every pin bump.
- **A `#` comment among JSX children renders as visible text.** Comments are
  only comments outside the JSX tree; inside it they become a text node and
  ship to the page. Keep notes in the docstring or above the `return`.
- **A page method named `set<Field>` collides with the state setter.** A
  `has zoom: float` compiles to a state cell plus a `setZoom` binding, so a
  `def setZoom` in the same component is a duplicate declaration and the
  whole Vite build fails with a 503 at request time (`jac check` passes:
  the clash only exists in the emitted JS). Name the method something else.
  Worse, an **imported function** named `set<Field>` doesn't even fail the
  build: the generated setter shadows the import silently, so every call
  updates React state instead of doing its job (issue #131, `setThemePref`
  vs `has themePref`). Never declare a `has` whose setter name an import uses.
- **A docstring as the first statement of a plain `def` is a parse error**:
  use a `#` comment above the `def`.
- **A page mounts once, because the layout reads `jacIsLoggedIn()` at render
  time.** Until Sep 2026 it read it in `can with entry` (an effect), so every
  full load painted a bare page first and then remounted it inside the
  chrome, and the pages grew defences that must stay: a one-shot URL param
  is read in entry but consumed in the effect that acts on it (see
  `pendingTaskId` on the board), and a call that must reach the server
  exactly once (the GitHub install completion, #187) strips the param and
  starts the call BEFORE the first await, keeps the in-flight promise in
  module state, and awaits that same promise from every mount. Keep those
  patterns: a `has` flag or a `Ref` is per instance, and a remount is still
  one route change away.
- **A new page opens at its top.** The layout resets the scroll on a path
  change, in a layout effect so it runs before a page's own effects and a
  section's deep link still lands; Back and Forward keep what the browser restores
  (a capture-phase `popstate` listener says which it was: `@jac/runtime` does not
  export the router's navigation type).
- **The page is blank until the bundle runs, then paints its frame at
  once.** The HTML shell is an empty `#root` plus the bundle: there is no
  boot script, `jac.toml` carries plain metadata only. (An inline
  `[[client.app_meta_data.scripts]]` placeholder was tried on 2026-09-17;
  the jachammer deploy runner rewrites `jac.toml` while staging and cannot
  carry a multi-line string, so it failed every deploy and was dropped.)
  The header reads the cached workspace name and account from `lib/session.jac` (`flowline-org`,
  `flowline-account`, written when `/user/me` resolves), so it never shows
  the wordmark and then the name. A page renders its loaded frame with
  skeleton rows on the first data load only, sized by per-browser caches of
  the last visit (the `*_KEY` globs in `lib/session.jac`: the board's step
  count, overview, roadmap, GitHub, the board's filters, and the scoped
  project from `lib/project`). `forgetSession` clears every cache
  when a session starts or ends, so another account never inherits a name
  or a shape. The swap to
  the content goes through `components/common/Reveal` (a 150ms cross-fade in
  one grid cell, so no frame in between is blank; the frame comes back if
  `ready` drops with nothing on screen, a retry after a failed first load)
  and a page never re-skeletons: a refetch keeps the rows under `aria-busy`
  and shows `components/common/Busy` after 300ms.
- **`{if}` inside a `{for}` slot body takes no braces** (`if x { <li/> }`,
  not `{if x {…}}`): the compiler rejects the wrapped form (E2023).
- **Placement is inferred and pinned in `jac.toml`, never in source.** Since
  jac 0.35 the `cl`/`sv` markers are syntax errors; `[placement.pins]` is the
  override. `models` and every `services` module carry a module-level
  `"server"` pin, keyed by the dotted path (`"services.github.events"`):
  without it a page's plain import of a walker pulls the whole module
  (abilities included) into the browser bundle and the build dies with
  "Client pathway failed to lower this edge reference shape". **A new
  service module needs its own pin line.** Since 0.37.23 a pin is placement
  only: it never exposes a walker, `:protect` does. The three `lib/utils`
  helpers are pinned `"client"` because an evidence-free `def:pub` in a
  web-app is otherwise a server endpoint. `jac check <page> --placements`
  prints every verdict with its evidence.
- **`[placement] default = "server"` is load-bearing for deploys.** At the
  `"native"` default, `jac build --as client` (the path a jachammer deploy
  runs) compiles pure `constants.jac` to wasm and the browser reads
  `STATUSES` through lazy stubs: the board dies with "X is not iterable"
  on the deployed bundle only. `jac run` never reproduces it, so verify a
  placement change with `jac build --as client main.jac` too.
- **`.jac/cache` can serve a stale build after editing an `.impl.jac`.** If a
  fix does not appear under `/compiled/…`, delete `.jac/cache` and
  `.jac/client/compiled`, then restart.
- **`max()`/`min()` over a list compiles to JS `Math.max(array)`, which is
  `NaN`.** Any guard like `max(xs) > 0` then silently fails. Compute peaks
  with an explicit loop in client code.
- **`len()` on a dict compiles to `.length`**, which is `undefined` on a plain
  JS object, so `len(d) > 0` is silently always false (it type-checks). Track
  emptiness with a separate `bool` field. `len()` on a list is fine.
- **A local in a nested `def` or an `impl` must not reuse an enclosing name.**
  The client codegen declares a local with `let` only when no enclosing
  scope has the name, so `what = asked` in a component helper assigned to
  the `what` prop (a `const`: "Assignment to constant variable" at runtime),
  and a `rows` local in a page method would write the page's `has rows`.
  `jac check` sees neither. Pick names no prop, `has` or render local uses.
- **A name first assigned inside an `if` is block-scoped in the compiled JS**
  and is `ReferenceError` after the branch. Initialise it before the branch.
- **A `has` flag cannot arbitrate a shared Escape.** A Radix dialog flips its
  own open state during the same keydown that reaches a page-level listener, so
  the listener reads the flag as already closed and dismisses its own surface
  too. Ask the DOM instead (`[role=dialog][data-state=open]`).
- **Nothing reachable from a `useEffect` body may `return None`.** React
  skips a cleanup that is `undefined`, but `None` compiles to `null`, which
  it happily calls: the page dies with "w is not a function" on the effect's
  NEXT run, so it hides behind whatever condition takes the early exit and
  `jac check` never sees it. Give an early exit a real no-op cleanup
  (`timer: any = 0;` … `return lambda { if timer { window.clearTimeout(timer);
  }};`). The trap is that this is not only about `return` written inside the
  effect: a ONE-STATEMENT effect lambda compiles to an expression-bodied
  arrow (`useLayoutEffect(lambda { fitZoom(); }, …)` emits `() => fitZoom()`),
  which is transparent to its callee's return value. `fitZoom` is safe today
  only because its own returns are bare; a `return None` added anywhere in a
  function an effect calls turns into that effect's cleanup, with no `return`
  visible at the effect at all.
- **`has` state is a live cell on jac 0.37.** `has fProject` compiles to
  `useJacState(...)` read through `.val`, so a write is visible to the next
  statement, inside helpers and after `await`. Most handlers were written
  for the 0.34.x runtime, where the same field was a `useState` snapshot
  that stayed stale for the rest of the handler; they pass the new value as
  an argument or keep it on a `Ref`, which is still correct and stays.
  Keep the habit of building a new list in a local and assigning once
  rather than appending twice around a walker call.
- **A dependent entry reads the live cell, so an entry write fires it
  twice.** `can with [x] entry` runs on mount and reads `x` through the
  cell; an `entry` that assigns `x` in the same commit is visible to that
  mount run, and the re-render's changed deps run it again (the old log
  page fetched its week twice, #225). A value known at render time is the
  `has` default (the board's `fProject: str = currentProject()`), never an
  entry assignment.
- **Open a dialog from a menu item only once the menu has closed.** The
  menu's exit animation delays its unmount, and the unmount pulls focus out
  of a dialog opened in `onSelect`, so the next keys land on `<body>`.
  Record the ask in `onSelect` and open it from the content's
  `onCloseAutoFocus` in a `setTimeout(0)` (`FilterSets.jac`).
- **A Radix `Select` shows its placeholder only for the value `""`.** A
  sentinel such as `"none"` with no matching item renders an empty
  trigger and no muted styling. Seed `""` for "nothing picked" (project on
  the task sheet and the repo picker); keep a sentinel only where an item
  carries it.
- **Put a `by llm()` function's rules in the function's own `sem`.** A
  field-level `sem` shaped the answer when a module ran on its own, but not once
  it ran inside a service app (met on the review engine, gone since #195). Nothing
  calls `by llm()` since #197; keep this if one comes back.
- Client-side: `is None` misses `undefined`; `params["id"]`, never `.get()`;
  rebind state rather than mutating.

## Verification

**API gates**: the suite lives in the scratchpad, not the repo; it signs up two
accounts and asserts CRUD plus tenant isolation: cross-account reads return
nothing, and foreign-jid `UpdateTask` / `MoveTask` / `DeleteTask` /
`SaveProject` are all no-ops, and every list filter (`project_id`,
`step_id`, `task_id`) yields nothing for a foreign id. Paging gates: pages partition
the set with no repeats, `total` is stable across pages, a page past the end
is empty, `page_size` clamps. Re-run something equivalent after touching
walkers or `owned()`. The repo's `tests/smoke/api_gate.py` carries the
tally parity suite: tasks across statuses, projects and
categories, some created Done and some moved there, then deletes and a
re-parent, and `TaskCounts`, `BoardSnapshot`, `TaskHistory`, `GetFlowLine`
counts (the board and the flow line per project, summed) and `ListTasks`
totals must equal a brute-force pass over
`ListTasks(scope="all")` each time. Run it after touching a tally write
point or a reader.

**Browser QA**: `exojac browse` drives a browser (`open <url>`, `snapshot`,
`click @e5`, `fill @e3 text`, `errors`, `console`, `network requests`,
`screenshot`). `errors` and `console` keep what earlier pages said, so pass
`--clear` before the step being judged. Assert on rendered text, not just
coordinates: a stale `@eN` ref can produce a phantom pass.

**Docs site** (`docs/`, MkDocs Material, published to GitHub Pages by
`.github/workflows/docs.yml`, and only while the repository variable
`PUBLISH_DOCS` is `true`). The API and data graph reference is generated
from the `.jac` sources by `docs/hooks/jac_docs.py`: a new or renamed walker
needs a `::: walker <Name>` line on its `docs/content/api/` page, or the
strict build fails. Build with `mkdocs build -f docs/mkdocs.yml --strict`.

**CI** (`.github/workflows/ci.yml`) runs on every PR and on pushes to
`main`/`dev`, with the exojac release named by `EXOJAC_VERSION` in the
workflow. The `check` job runs `exojac install`, `exojac check` of `flowline`
and of `bridge`, `exojac fmt --check .`, `tests/smoke/scale_check.py` (type sizes on
the scale, and the spacing ratchet), a build of `bridge` (it must be one file)
and `exojac test bridge`. The `serve` job runs once, beside a Postgres 17
service container (the root `jac.toml` names the Postgres store): it
builds the program, starts it with `tests/smoke/serve.sh` beside
`tests/smoke/github_stub.py` (a local stand-in for the few GitHub endpoints
the app calls; the App env and `GITHUB_API_BASE` / `GITHUB_WEB_BASE` come
from the workflow, no secrets) and drives it: `tests/smoke/api_gate.py`
(register, sign in, walkers, tally parity, log and history paging, saved
filter sets, the AI settings, a concurrent burst), `webhook_gate.py` (the connect round trip, the back-fill, signed
deliveries queued by the receiver and applied by the drain, three workspaces
kept apart, the scheduled pass), `automation_gate.py` (entry rules and the
label, merge and review triggers), `agents_gate.py` (Start agents and its refusals, the
keys (an OpenAI one from before #195 asked for again), Claude or Codex chosen for every
role or one, the agent and skill file each role is given and what an edit of them may
change, a project's main repository, the run API's refusals), `mcp_gate.py` (access tokens, both
protocol shapes of `/mcp`, every tool against its walker, a read-only token,
the per-token limit, two workspaces' tokens kept apart), `acp_gate.py` (whole
coding runs, what starts and stops the agents, a refused key, one role on Codex beside
the others on Claude (its key over the protocol, a checkout only Building's agent can write, never its `.git`), an ask
that makes a run wait (its diff, `AnswerPermission` and its refusals, a yes that lets the
edit through, a no the agent goes on from, a cancel while waiting with the agent's ask
answered cancelled, nobody answering and a retry that asks again, a sandbox killed while
it waits, and an edit off Building refused with nobody asked), the push (a person's no,
Codex's change held there too, a cancel at the push, a yes that pushes and opens the pull
request, which is linked and moves the task to In review, whose run reads its head, then
a review on GitHub asking for changes and the follow-up it sends back, told the review and adding a
commit to the same pull request, a person's move back as a follow-up too, and no fourth; a task a person moved
first, a reply GitHub lost, and a push GitHub refuses), then a chat: two messages in one session, its token creating and moving a task and refused between messages, Stop,
the idle stop and a new session told the conversation, the repository, one sandbox
a workspace and the newest 20 kept; then the repository token: a private repository
cloned with a token for it alone, write or read, a fresh one past its age and none in any
reply or log, a refused write token skipping the run and the next move, the
installation's acceptance reaching the workspace, and a repository it does not hold;
then a project that runs on its own: Ready to Done by verdicts alone through Design, a
review's changes and Final check's cleanup (each comment, review, label and merge on the
stub, the merge after the checks, the cleanup a second pull request, Done's summary last),
and the stops (`hold`, a verdict the step does not offer, a failing check, a merge GitHub
refuses, a check that never finishes, a fourth round of changes);
the built bridge, a clone from the stub's
own repository and `fake_agent.py`, with no model and no container. The other gates need a
server with no sandbox host, so it starts the server again with
`FLOWLINE_SANDBOX=fake` through `FLOWLINE_GATE_RESTART` and puts the plain one back;
`FLOWLINE_BRIDGE` names the bridge, and a run's two tokens are read from its `job.json`)
and `browser_gate.py` (Playwright:
the landing page as a visitor (its three sections, each a header link that lands, the
questions saying Flowline sets the line, a dashed edge only on the chip of a row an agent
works, a footer of links only, no stand-in text, and on a phone one filled button on its
first screen and a phone's own picture of the board),
sign in on one card with its privacy line under the button and a picture of seven
solid steps, sign up, setup saying a workspace could not be read, with no form (#270), then its
one centred card, which draws the seven steps it gives every workspace (`SETUP_TEMPLATE`, the
Software team), Design under Building, create a task
and see its row survive a reload, the board's GitHub and AI columns away
until each can fill and its title column capped, an empty step folded to a line that takes a
drop, a step's header naming its owner role ("Anyone" on a step anyone holds) and no
Role column, the header's tools on a row of their own at 1440 and at 1280, New task in
ink, a field's halo and a dialog on the sheet's motion, a moved row
travelling to its new place and still under reduced motion, the step
line pinned while the board scrolls, marking the step in view
and jumping to a step on a click, the phone's board (the first task above y 160, the
step strip's menu, search and filters behind their icon, the project picked in the
header, every row 64 px and two lines, and every control on every page answering for
44 by 44 px, a row swiped for Move and Done and held for the step menu, the Overview's h1
the large title that folds into the bar), the task sheet docked beside the list and read
as a document (a 22 px title, notes that grow and render, an add row, travel in words),
the row's title flying to it, the Keyboard sheet that ? opens,
with every key under this machine's names, the
flow line, roadmap and overview, the
workspace cache, a card as the raised surface in both themes, every page's text at
one of the six sizes and every control that draws a box at 28, 32 or 40 px, the Settings
window (⌘,, its gear and the workspace menu open it, its size, nav and title held still in
every section, ⌘K finding a section by what it holds, an old `/workspace?tab=` link
opening it over the page, ⌘/ opening the chat over it, and on a phone its list then one
section), the workspace menu (the email inside, Appearance, the help, Sign out), a cut strip fading
on its cut side (the step line), the Agents page's bar in each of its states and Start agents, its Settings
tab (the keys, the limit, Ready for agents, every key button landing on its field, Pause all agents
and Resume), a project's Settings tab (its repositories and their switches, Runs on its own, Rename
and Archive, opened from Settings › Projects), an agent for each
role that owns a step, with no switch, each with a skill file of its own, one edited in place, kept
while another page is open, saved without losing another page's edit, replaced from a
file, downloaded and put back on Flowline's version, an edit role's allowed commands
(a joined one refused before anything is sent, two saved and kept over a reload, a
reading role with none), its model from the app's own
dropdown, one side at a time on a phone and beside the chat, Claude or Codex chosen for
every role from the bar and for one from its skill file, on a desktop and as a phone's
sheet, the chat saying it needs an Anthropic key, a
project's main repository, each role naming its agent in Settings, the Overview's agents this week, a row's AI cell drawn
dashed while its agent codes, the chat (its button at the top right of every page's
header, the docked panel, a fresh chat's three questions that fill the composer, no
model in its head, the repository chip, an answer and its steps, ⌘/, New, no standup
button, the phone's sheet;
the server's replies stood in), an MCP token made and
revoked in Settings, no dashed edge on anything that is not AI's work, then
GitHub's install redirect against the
stub with exactly one `CompleteGithubInstall` (the connect card listing Contents and the
GitHub section's note on it only where the server runs coding agents), two filter sets
saved on the board and one renamed, the Filter popover (every facet with its counts, Role first,
the keyboard, Due kept on the account, a facet typed into search), a row's AI chip
catching up when its sheet finds the run ended and a
coding run's plan, steps and Cancel (its replies stood in: that server has no sandbox host),
the flow line as one line in the board's order, a side step hung under its host, each
label at its arc's top and clear of the others, no dashed path, a
step opened beside the line, the flow line page view only (Set by Flowline, no
editor, and a step that opens its work and a row that opens the task sheet),
Settings' roles read only beside the steps each owns and People's old
address on General, the roadmap opened on the weeks that hold its work with no
person on a bar, each bar titled in it or beside it and Today in ink, and, on a phone, as
a list by week, the Overview's sentence, its figures at 34 px with how each moved on last
week, one Throughput card and History's cards ending together, a second project: a page
opened before one is picked, and the board's New task, then New project over the page from
the sidebar's +, ⌘K and Settings › Projects, Activity's sidebar opened by its address, and
last Sign out: "You signed out", a sign-in refused for too many tries saying so and for how
long, and ⌘K's
Sign out forgetting the workspace in the browser). Each
gate account names a client address of its own in `X-Gate-Client`, which the
gated server reads (`JAC_TRANSPORT_CLIENT_HEADER`), so the registration limit
counts them apart. CI drives Chromium; `FLOWLINE_GATE_BROWSER=webkit` (or
`firefox`) runs the browser gate in another engine. **Format with the release CI installs**: the formatter's
output is the release's. `exojac check flowline` checks every module of the
app's two spaces at once, but it does not bundle the site: `exojac build flowline` is
what reports a page that fails in Vite, so build after touching wires or a
page's imports of npm packages.

**Sign-in with Google or GitHub**: see "Accounts and the organization"
above for the variables. `components/auth/SsoButtons` caches what the
server offers (`flowline-sso` in localStorage) and asks again once per tab,
so check a config fix in a new tab.

## Repo conventions

- **`main` is protected**: branch → PR → merge. Direct pushes are rejected for
  everyone, including admins. Merged branches auto-delete.
- **No `Co-Authored-By: Claude` trailers** in commits.
- `PLAN.md` (current working plan) is gitignored; shipped plans are archived in
  `plan-archive/`.
- **UI rules live in `.claude/rules/ui.md`**, which Claude Code loads when a file
  under `components/`, `pages/` or `styles/` is opened, and the routine for a UI
  change (measure on `dev`, verify, gate, pictures) is the `ui-change` skill in
  `.claude/skills/ui-change/`. A rule or a check that a fix teaches goes there
  with its issue number, not into this file.
- Product copy must describe what the app actually does. The source design mock
  carries invented testimonials, usage metrics, pricing and integrations
  (Slack/Teams, blocker alerts, a 14-day trial); none of that shipped, and the
  FAQ states the honest "not yet" answers instead.
