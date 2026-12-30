# Connect GitHub

The GitHub page needs a GitHub App of its own. Once installed on the
repos you choose, issues and pull requests reach an open board within seconds,
issues import as tasks, and a card can open or close an issue.
{ .fl-lede }

!!! info "The GitHub App is not GitHub sign-in"

    Signing in with GitHub only proves who someone is, and that OAuth token is
    discarded. Reading issues and pull requests needs a credential of
    its own, which is what the App provides. flowline stores an
    **installation id, never a token**: each request mints a one-hour
    installation token in memory and drops it. A coding run's sandbox is
    handed a token for its one repository, which is not stored either
    ([below](#contents-read-and-write)).

## 1. Create the App

Open <https://github.com/settings/apps/new> (or your organization's
**Settings, Developer settings, GitHub Apps**) and fill in:

| Field | Value |
| --- | --- |
| Callback URL | `<ORIGIN>/github` |
| Setup URL | `<ORIGIN>/github`, with **Redirect on update** ticked |
| Request user authorization (OAuth) during installation | **On** |
| Webhook | **Active**, URL `<ORIGIN>/webhook/GithubEvent`, secret from `openssl rand -hex 32` |
| Webhook content type | `application/json` |
| Subscribe to events | Issues, Pull request, Pull request review, Sub-issues |
| Repository permissions | Issues: read and write, Pull requests: read and write, Metadata: read, and Contents: read and write where the server runs [coding agents](sandbox-host.md); Checks: read and Commit statuses: read for a project that [runs on its own](../concepts/coding-runs.md#approve-merges-the-pull-request) |

`<ORIGIN>` is the address people reach the app at, with its scheme, such as
`https://flowline.example.com`.

Installation events (`installation`, `installation_repositories`) are sent to
every App without subscribing. `/github` opens the Settings window on its
GitHub section, which finishes the install round trip; an App registered with
`<ORIGIN>/workspace?tab=github` URLs works the same way.

!!! note "Pull requests: read and write"

    Write access to pull requests is for label sync, where an arrow's GitHub
    label goes on a task's linked pull request rather than its issue (see
    [GitHub sync](../concepts/github-sync.md#writing-back-to-github)).

### Contents: read and write

A [coding run](../concepts/coding-runs.md#the-clone) clones its repository
with a token GitHub mints for that one repository: **Contents: write** for a
run that may change files (on Building, the step a pull request leaves from),
**read** for every other run and for the chat. The write token also pushes the
run's own branch, once a person has said yes to its change, and Flowline then
opens the [pull request](../concepts/coding-runs.md#the-pull-request) with the
App's installation token. A server that runs no coding agents does not need
this permission.

- The token goes to the run's sandbox only. Flowline does not store it, no
  reply or log carries it, and git is given it through its environment, never
  in the checkout's `.git`.
- GitHub's token lasts an hour, so a run older than 45 minutes is handed a
  fresh one.
- **An App registered without it:** adding the permission sends every account
  that installed the App a request to accept it (an organization owner accepts
  it under **Settings, GitHub Apps**; a personal account under **Settings,
  Applications, Installed GitHub Apps**). Until they accept, a run that may
  change files is skipped ("GitHub has not been given the Contents
  permission."), and the other runs and the chat clone public repositories
  only. A workspace learns of the acceptance from the App's `installation`
  event, or from the next token GitHub gives.
- **Settings, GitHub** says so while it is missing, where the server runs
  coding agents, and the connect card lists it only there.
- **A merge needs it too.** A project that runs on its own merges an approved pull
  request with the installation token, which takes Contents: read and write.
- **Protect the base branch.** A coding run pushes to `flowline/*` branches only,
  never forced, but a pushed branch runs the repository's workflows before anyone
  reviews it. A branch protection rule that requires a review keeps the agent's
  work off the base branch until a person has read the pull request.

### Checks and Commit statuses: read

Optional. On a project that runs on its own, Flowline merges a pull request it opened
once In review approves it and its checks pass, and these two permissions are how it
reads the checks: the commit's check runs and its commit statuses.

- **Without them** Flowline reads only GitHub's summary of the pull request
  (`mergeable_state`). It waits while that says a check did not pass, and the log
  says the permissions would tell it which one.
- **Adding them** asks every installation to accept them, as Contents does.

!!! danger "Two settings that are not optional"

    **OAuth during installation.** Installation ids are small integers, so a
    forged install link could name someone else's installation. Completing a
    connection proves the person who authorized can actually see that
    installation, and that check needs the OAuth code GitHub only sends with
    this box on. With it off, connecting fails with `exchange_failed`.

    **JSON deliveries.** GitHub's default content type,
    `application/x-www-form-urlencoded`, sends a body that is not JSON, and
    the receiver answers it `400` (`not_json`). The failure shows up in the
    App's delivery log.

## 2. Generate a private key and set the variables

On the App's page, **Generate a private key** downloads a `.pem`. Put it on one
line:

```bash
GITHUB_APP_PRIVATE_KEY=$(base64 -i your-app.private-key.pem | tr -d '\n')
```

Then fill in the rest of the GitHub App block in `.env`:

```bash
GITHUB_APP_ID=123456
GITHUB_APP_SLUG=your-app-slug            # from https://github.com/apps/<slug>
GITHUB_APP_CLIENT_ID=Iv23li...           # the App's own OAuth credentials,
GITHUB_APP_CLIENT_SECRET=...             # not the SSO pair
GITHUB_APP_PRIVATE_KEY=LS0tLS1CRUdJTi... # base64, or a PEM with literal \n
GITHUB_APP_WEBHOOK_SECRET=...            # the same secret the webhook uses
```

| Left empty | What happens |
| --- | --- |
| Any of the first five | The GitHub page says GitHub is not set up on this server and disables **Connect GitHub** instead of failing. `GithubStatus` names the missing variables in `missing_config`. |
| `GITHUB_APP_SLUG` specifically | The receiver cannot recognise the App's own echoes (see [GitHub sync](../concepts/github-sync.md#writing-back-to-github)). |
| `GITHUB_APP_WEBHOOK_SECRET` | The receiver answers every delivery `401`: there is nothing to check a signature against. |

## 3. Connect a workspace

Restart the server with the variables exported, then open **Settings** (⌘,), then
its **GitHub** section (`/workspace?tab=github` opens it too). While nothing is connected the page lists what the App will be able
to do (read issues and pull requests in the repositories you pick, receive
events when they change, write to an issue only when you create, close or
reopen one from a task, and, where the server runs coding agents, clone a
repository for a run and push its branch and pull request once a person says
yes) beside **Connect GitHub**. GitHub asks which account
and repositories to install on, then redirects back and the page completes the
connection once.

Once connected, a card at the top shows the GitHub account (`@login`), either
"Live · last event N ago" while deliveries are arriving or the last sync and
event times, **Sync now**, and a **•••** menu with **Re-sync history** (reads every
issue again) and **Disconnect**. Below it is a card for each repository this
workspace reads, with its project and how many of its switches are on; **Add
repository** picks one the installation was granted and the project its issues land
in. A repository's switches are on its project's **Settings** tab (the project's
fourth tab, beside Board, Flow line and Roadmap), which the card's **Switches** opens,
in two groups: **From GitHub**, where GitHub changes your tasks, and **To GitHub**,
where your tasks change GitHub. The same tab links a repository to the project, makes
one the main repository agents clone, and removes one. A repository added new starts
with the two From GitHub switches on and the three To GitHub ones off.

| Group | Switch | Effect |
| --- | --- | --- |
| From GitHub | Import new issues | New issues arrive as tasks on your start step. Turning it on brings in the repository's existing issues on the next sync, closed ones on Done. |
| From GitHub | Move tasks to Done | A closed issue, or a merged pull request on a card In Progress or in Review, moves the linked card to the done step. |
| To GitHub | Close finished issues | A card landing on Done closes its GitHub issue, and moving it back out reopens it. |
| To GitHub | Sync labels | Crossing an arrow with a GitHub label adds it to the issue or its pull request. Turning it on creates the labels in the repository. |
| To GitHub | Create an issue for each new task | A new task in the project opens an issue with its title and notes. One repository a project can have this on. |

Flowline's only other writes are a coding run's branch and pull request. **Import
issues** on a card opens that repository's issues (select some to import them as
tasks) and pull requests, with a link to its project's Settings tab above them.

## Local development: tunnel the webhook

GitHub cannot reach `localhost`. Point the App's webhook at a
[smee.io](https://smee.io) channel and forward it:

```bash
npx smee-client --url https://smee.io/<your-channel> \
  --target http://127.0.0.1:8000/webhook/GithubEvent
```

While iterating, the App's **Advanced** tab lists every delivery with its
response body and a **Redeliver** button. GitHub does not retry a failed
delivery on its own.

## Troubleshooting

| You see | Meaning |
| --- | --- |
| `not_configured` when connecting | One of the five App variables is empty in the server's environment. |
| `bad_state` | The install link was not started from this workspace, or a newer link replaced it. Start again. |
| `expired` | More than 15 minutes passed between starting and finishing the install. |
| `exchange_failed` | GitHub sent no OAuth code: turn on **Request user authorization (OAuth) during installation**. |
| `not_yours` | The GitHub account that authorized cannot see that installation. |
| Delivery response `unknown_installation` | No workspace has completed a connection for that installation id. |
| Delivery response `echo` | The App's own write (closing or reopening an issue) coming back. Dropped on purpose. |
| Delivery status `401` | The signature did not match: the App's webhook secret and `GITHUB_APP_WEBHOOK_SECRET` differ, or the variable is empty where the server runs. |
| Delivery status `400` | The webhook content type is not `application/json`, so the body is not JSON. |
| A reconnect banner | A GitHub call returned `401` or `404` and the connection was marked invalid. Reconnect from the GitHub page. |
| A run skipped with "GitHub has not been given the Contents permission." | The App does not ask for **Contents: read and write**, or the installation has not accepted it. See [Contents](#contents-read-and-write). |
| A run skipped with "the repository is not in the App's installation, or it was renamed or moved" | The installation was not granted that repository, or it has a new name: grant it on GitHub, or add it again under its new name. |
| A run skipped with "The GitHub App is no longer installed where this workspace connected it." | The installation was removed on GitHub. Reconnect from the GitHub page. |

For the full pipeline (receiver, queue, drain and reconcile poll) read
[GitHub sync](../concepts/github-sync.md). For the walkers, see the
[GitHub API](../api/github.md) and [Webhooks](../api/webhooks.md).
