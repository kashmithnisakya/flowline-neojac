# Run locally

Two ways to run the app, the Postgres database it needs, what it listens
on and where the data goes.
{ .fl-lede }

## Install dependencies

```bash
exojac install
```

`exojac install` reads `[dependencies.pypi]` (Python packages such as
`requests`, `pyjwt` and `cryptography`), the npm tree `[npm."eco/web"]`
(React, Radix, Tailwind and friends) and the Postgres store plugin under
`[packages]` from `jac.toml`, and records exactly what it installed in
`jac.lock`. The Python packages go into `.jac/venv`; the npm tree is installed
in `eco/web/`, where exojac writes `package.json` and `package-lock.json` from
`jac.toml`; the plugin is fetched into `eco/jac/` (all three are gitignored).
Run it again whenever those tables change.

## The database

The app keeps its graph in Postgres: `jac.toml` names the `pgstore` plugin as
the project's store, so every build uses it and the program does not start
without a database's address.

```bash
docker run -d --name flowline-postgres -p 5432:5432 \
    -e POSTGRES_USER=flowline -e POSTGRES_PASSWORD=<password> \
    -e POSTGRES_DB=flowline postgres:17

export DATABASE_URL=postgresql://flowline:<password>@127.0.0.1:5432/flowline
export JAC_STORE_TLS=off                 # only for a server that speaks no TLS
```

| Needs | Why |
| --- | --- |
| Postgres 17 or newer | The plugin refuses an older server when the program starts |
| A user that signs in with a password | The plugin signs in with SCRAM-SHA-256 and refuses a server that asks for no password |
| The right to create a schema | The first start makes the schema `flowline` and its tables |
| `JAC_STORE_TLS=off` for a local server | The plugin checks the server's certificate otherwise |

Any Postgres that meets these will do; the container above is the one CI
runs beside. Accounts are not in the database: the project keeps the standard
accounts plugin, which writes `accounts.db` in the data directory.

!!! note "A `graph.db` in the data directory"

    For a day in December 2026 the store was switched off and the graph was
    kept in `graph.db` beside `accounts.db`. Nothing reads that file now and
    nothing moves it into Postgres: a workspace made then starts empty, while
    its account still signs in.

## Load the environment

Only `DATABASE_URL` has to be set for a first run. Each optional feature reads
its variables from the **process** environment; the `.env` file is not read by
the server, so export it into the shell before starting:

```bash
cp .env.example .env        # once, then fill in what you need
set -a; . ./.env; set +a
```

[Configuration](configuration.md) lists every variable. With none set, the app
runs, the chat says this server has none, the sign-in page offers
email and password only, and the GitHub page says GitHub is not set up on this
server.

## Choose a mode

=== "Build and run"

    ```bash
    exojac run flowline
    ```

    Builds the app as `exojac build flowline` does, then runs it. One program
    serves the client's pages and the API on one address,
    `http://127.0.0.1:8000`. This is the form the smoke gates drive and the
    form a deployment runs.

    The build leaves the app in `dist/flowline-<platform>/` (for example
    `dist/flowline-linux-x86_64/`): the program `flowline`, which holds the
    client's pages, CPython beside it (`libneojac-python.so`) and the Python
    packages under `lib/`. Once built, the program starts on its own:

    ```bash
    exojac build flowline
    dist/flowline-linux-x86_64/flowline
    ```

=== "Rebuild as you edit"

    ```bash
    exojac dev flowline
    ```

    Builds the app, starts it, and from then on builds again what each edit
    reaches. The page is served by Vite's dev server at
    `http://127.0.0.1:8000` (`--listen` takes another address or port), and the
    server program listens on a free port of its own: the dev server passes on
    to it every request that is not its own. A page edit is one compile and the
    open page reloads; the program is stopped and started again only when what
    it is made from changed. A build that fails prints the diagnostics and
    leaves what is running as it was.

Stop either with ++ctrl+c++.

## The address

The app listens on `127.0.0.1:8000` unless `JAC_FLOWLINE_LISTEN` says otherwise:

```bash
JAC_FLOWLINE_LISTEN=0.0.0.0:8080 exojac run flowline
```

An address it cannot listen on is said in one line and the program stops
before it opens its data:

```text
flowline can't listen on 127.0.0.1:8000: Address already in use. To listen elsewhere, start it with JAC_FLOWLINE_LISTEN=<host>:<port>.
```

It never moves to another port by itself.

## First run

1. Open <http://127.0.0.1:8000> and choose **Sign up** (or go straight to
   `/login?mode=signup`).
2. **Name your workspace** and its first project, on one card. One account is
   one organization: everything it owns hangs under the account's own graph
   root, and every task belongs to a project.
3. **Continue** gives the workspace the Software team flow line (Incoming,
   Ready, Building, Design, In review, Final check, Done) and its four roles.
   There is nothing to choose: every workspace works the same steps. See
   [Flow lines](../concepts/flow-lines.md).
4. Three steps follow, each one you can skip:

    | Step | What it does |
    | --- | --- |
    | GitHub | Connects the GitHub App, picks the project's repository and brings its open issues in (Import new issues on). GitHub's install sends you back to this step. |
    | Agents | Claude or Codex, and that maker's key, then **Start agents**. Without a sandbox host (`FLOWLINE_SANDBOX`) it says so instead. |
    | Tests | The command the step that opens a pull request may run without asking (Building, on the Software team line). |

5. **Open the board** ends setup: the board, or the new-task dialog
   (`/board?new=1`) while the workspace has no task. What was skipped waits in
   the sidebar's **Getting started** list, which ticks each item by what is true in
   the workspace.

Once a flow line exists, `/setup` sends you to the board, unless the address names
a step (`/setup?step=github`).

## Useful local URLs

| URL | What is there |
| --- | --- |
| `/` | The public landing page |
| `/login` | Sign in; `?mode=signup` opens the sign-up tab |
| `/flowlines`, `/board`, `/roadmap`, `/overview`, `/ai`, `/workspace` | The app (signed in) |
| `/setup` | Setup: the workspace and first project, then GitHub, the agents and the tests (`?step=`) |
| `/workspace?tab=github` | The GitHub connection (`/github`, the App's callback, renders the same section) |
| `/workspace?tab=preferences` | The theme |
| `/__jac/auth/` | What signing in takes, as JSON. It answers `200` as soon as the server is up, so the gates wait on it. |
| `/metrics` | Prometheus metrics, with basic auth, when `GRAFANA_ADMIN_PASSWORD` is set; `404` otherwise |

## Where the data lives

| What | Where |
| --- | --- |
| The graph: every workspace's nodes and edges | The schema `flowline` of the database `DATABASE_URL` names |
| Accounts and sessions | `accounts.db` in the data directory, `.jac/data/flowline` in the project by default |

`JAC_FLOWLINE_DATA` names another data directory. The default is an absolute
path fixed when the app is built, so a program copied to another machine needs
the variable set.

## Troubleshooting

| Symptom | Cause and fix |
| --- | --- |
| `flowline can't listen on ...: Address already in use` | Another program (often an earlier run) holds the port. Stop it, or set `JAC_FLOWLINE_LISTEN`. |
| `flowline can't start ...: the Postgres schema flowline has no address` | `DATABASE_URL` is not set in the shell that starts the program. See [The database](#the-database). |
| `flowline can't start ...: is on a Postgres older than 17` | The plugin needs Postgres 17 or newer. |
| `flowline can't start ...: the server does not ask for a SCRAM-SHA-256 password` | The database lets the user in with no password (`trust`). Give the user a password and a `scram-sha-256` line in `pg_hba.conf`. |
| `flowline can't start with the data it kept in ...`, for another reason | A node type changed under kept data. Give the new field a default. |
| Data seems to vanish after building on another machine | The default data directory is an absolute path from the build. Set `JAC_FLOWLINE_DATA`. |
| `exojac check flowline` passes but the build fails in Vite | The bundler resolves what the checker does not, such as an npm import. Read the build's output. |
| A page renders with no styling | Tailwind only scans the directories `styles/global.css` names with `@source`. Add the new directory there. |
| A walker answers `500` and the reply says only `<name> failed` | The exception and the calls it passed through are printed on the server's output. |
| GitHub's deliveries are all answered `401` | `GITHUB_APP_WEBHOOK_SECRET` is empty or differs from the App's secret. See [Connect GitHub](github-app.md). |
| The chat says this server has none | The server has no [sandbox host](sandbox-host.md). |
