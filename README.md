# flowline

Your GitHub issues on one line, with an agent for every role: a board that
follows the flow line, and a coding agent for each role that owns a step.

Built entirely in [Jac](https://www.jaseci.org/) on
[neojac](https://github.com/jaseci-labs/neojac): a graph-native server and a
JSX/React client with shadcn-style UI, compiled into one program.

This repository is Flowline on neojac. The jaclang release it was ported from
is [kashmithnisakya/flowline](https://github.com/kashmithnisakya/flowline).

**Documentation:** <https://kashmithnisakya.github.io/flowline-neojac/> covers running
it, the data graph, every API walker and deploying it (sources in
[`docs/`](docs/)).

## The flow line is the board

Setup is one card: name the workspace and its first project. Every workspace
gets the same flow line, **Software team**: seven steps across four roles from
the GitHub issue pool to done. GitHub labels, a linked PR, a review and a merge
move work along it, and steps can require a due date or a PR before work enters
them. The board's step groups are those steps, in the same order, and it opens
with a new task ready to type.

Flowline sets the flow line, and nobody edits it. On the flow line page, drag
the empty canvas to pan, zoom with ctrl or cmd and the wheel (or a pinch), and
press F to fit. Flow shows the steps as they are laid out; Lanes lays them out
by owner role. Click a step to see its tasks beside the line.

Every step carries a *kind* behind its name: start, active, handoff, blocked or
done. The kind is what the app understands.

## What it does

- **A board built from the flow line**: its steps in order, with every step
  joined on one line above the work
- **The board writes the log**: creating a task and every move land in the
  log automatically, with timestamps and issue/PR links, and a move names the
  step's owner role
- **A task sheet** beside the board: where the task sits on the route, a Move
  menu, the properties in use, its AI runs, notes, checklist and its history
  from the log.
  On the keyboard, M on a card opens the move menu (number keys pick a step),
  J and K step the open sheet through the cards, N starts a new task and /
  filters
- **Handoffs ask for detail**: moving work to a handoff or blocked step asks
  (optionally) for a review-by date, a PR link or what is blocking it
- **Free-text categories and tags**, and repos attached to projects
- **Board filters** kept on your account, and a set of them saved under a name
  and picked again
- **A roadmap**: one project's dated tasks on the weeks that hold them, each a
  bar from its start date to its due date
- **GitHub, live**: install the app on the repos you choose; issues opened,
  closed or reopened and pull requests merged on GitHub land on an open board
  within seconds, import issues as tasks, see a linked pull request's state on
  its task, and open an issue from a task
- **An Overview** that leads with what needs someone (overdue, blocked, waiting
  on review, due this week, gone quiet), then this week's figures and charts
  and the projects
- **Chat**, from the corner of every page: Claude Agent SDK in a sandbox reads
  your workspace through Flowline's own tools (and, if you ask, a copy of the
  repository) and answers questions about it or writes the standup note. It
  cannot change anything yet. It docks as a column on wide screens and runs on
  your workspace's own Anthropic key
- **An agent for every role**, off until you turn it on: when a task lands on
  one of its role's steps, the role's coding agent works on it in its own copy
  of the repository, in a sandbox, on your workspace's own Anthropic key. The
  AI page lists every run and what is sent
- **Light and dark**, chosen under Workspace, Preferences (or the account menu)
  or followed from your device

## Install neojac

neojac ships as a single native binary, with its own Python and Node:

```bash
curl -fsSL https://github.com/jaseci-labs/neojac/releases/latest/download/install.sh | bash
```

Run `neojac --version` afterwards to confirm it is on your PATH. `jac.toml`
says which release the app is written for (`neojac = "0.6.13"`), and CI runs
the same one.

## Run the app

```bash
neojac install            # the PyPI and npm packages jac.toml lists
neojac run flowline       # build the app and serve it at http://127.0.0.1:8000
```

While developing, `neojac dev flowline` rebuilds and restarts the app as you
edit. `neojac build flowline` writes the program to
`dist/flowline-<os>-<arch>/`, to be run anywhere: `dist/flowline-*/flowline`.

The program serves the pages and the API on one address:
`JAC_FLOWLINE_LISTEN` names another (`JAC_FLOWLINE_LISTEN=0.0.0.0:9000`), and
`JAC_FLOWLINE_DATA` the directory its data is kept in. The graph is kept in
Postgres 17 or newer: `jac.toml` names the `pgstore` plugin, and the program
reads the database's address from `DATABASE_URL` and does not start without
it (the steps are in `.github/workflows/ci.yml` and the docs). Accounts stay
in a file in the data directory.

Copy `.env.example` to `.env`, fill in what you need and export it before
starting the program (`set -a; . ./.env; set +a`): the server reads its
environment, not the file. Everything in it but `DATABASE_URL` is optional:
leaving a Google or GitHub pair (`SSO_*`) empty simply hides that sign-in
button. People can always sign up with an email and a password.

## Connecting GitHub

The GitHub page needs its own **GitHub App**, which is separate from the
way people sign in to Flowline: reading issues and pull requests needs a
credential of its own.

Create one at <https://github.com/settings/apps/new>:

| Field | Value |
| --- | --- |
| Callback URL | `<HOST>/github` |
| Setup URL | `<HOST>/github`, with "Redirect on update" ticked |
| Request user authorization (OAuth) during installation | **on** |
| Webhook | **Active**, URL `<HOST>/webhook/GithubEvent`, a secret you generate (`openssl rand -hex 32`) |
| Subscribe to events | Issues · Pull request · Pull request review · Sub-issues (installation events are sent to every App on their own) |
| Repository permissions | Issues: read and write · Pull requests: read and write · Metadata: read |

The OAuth-during-installation box is not optional. Installation ids are small
integers, so completing a connection requires proving the person who
authorized can actually see that installation; with the box off, that check
cannot run and connecting is refused.

Generate a private key, then set `GITHUB_APP_ID`, `GITHUB_APP_SLUG`,
`GITHUB_APP_CLIENT_ID`, `GITHUB_APP_CLIENT_SECRET`, `GITHUB_APP_PRIVATE_KEY`
(see `.env.example` for the base64 one-liner) and `GITHUB_APP_WEBHOOK_SECRET`,
the same secret you gave the webhook. Leave any of the first five empty and
the GitHub page says GitHub is not set up on this server instead of failing;
leave the webhook secret empty and every delivery is refused, since the
receiver has nothing to verify one against.

What the app stores is an installation id, not a token: each request mints a
one-hour installation token in memory and drops it.

### What syncs live

GitHub posts each change to `/webhook/GithubEvent`. The receiver checks the
signature before it reads anything else, and then only queues the delivery:
it never calls GitHub and never touches a workspace. An open board applies its
own queue every 20 seconds, so a card appears or moves without a reload, and
the GitHub page's connection strip shows "Live · last event N ago". What lands
this way, for the repos you track:

- an issue opened, edited, closed, reopened, deleted or transferred (a closed
  issue moves its card to your done step when the repo has "Move a card to
  Done when its issue closes or its pull request merges" on)
- a pull request's state on its task, and a merge moving the card to done
  under the same setting
- a review requested on a linked pull request or answered with an approval or
  a change request
- sub-issue links added or removed
- the App suspended, unsuspended or uninstalled, and repos removed from it

The log entry carries the event's own time, not the time someone next opened
the board.

### What the reconcile pass still does

The GitHub poll runs on a server schedule, every 5 minutes per connected
workspace, on a cooldown: every 15 minutes while deliveries are flowing, every
tick otherwise. No page load waits on GitHub: the board and the GitHub page
read what the last pass stored, and Sync now runs a pass by hand. It catches
history from before the webhook existed and anything delivered while the app
was being deployed. GitHub does not retry a failed delivery on its own; the
App's Advanced tab lists every delivery with its response and a Redeliver
button.

Flowline writes to GitHub in three cases: an issue you explicitly create from a
task; per repo and off by default ("Close the issue when its card moves to
Done"), the issue's state, closing it when its card reaches your done step and
reopening it when the card moves back out; and per repo and off by default
("Add the flow line's labels as work moves"), the labels on your flow line's
arrows, such as `validated` or `ready-to-review`, added as work crosses them
and taken off as it moves on. The receiver drops the App's own echo of each,
so the card is not moved or logged twice. Titles and assignees are never
written back.

## License

[MIT](LICENSE)
