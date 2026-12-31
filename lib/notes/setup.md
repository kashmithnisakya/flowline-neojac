# setup

Setup's four steps (#291 item 10) keep the one in hand in the address
(`/setup?step=github`), so a reload, or the way back from GitHub, lands on it.

## INSTALL_BACK

The page a GitHub App install began on, kept in this tab's `sessionStorage` while GitHub
has the tab. The App's setup address is `/github`, so `backToSetup` reads it there.

## backToSetup

On `/github` after an install that began in setup: send the tab to setup's GitHub step
with GitHub's query, in place of the Settings window, so the install is finished there.

## askedStep

The step the address names, or "" for none (the first).

## showStep

Move to a step without a route change: the page is the same, so only the address and
the scroll move.

## installFromAddress

GitHub sends the install back to `/github`, which the layout hands on to
`/setup?step=github` with its query when the install began in setup (`INSTALL_BACK`).
The install is finished exactly once however often the step mounts: the query is
stripped and the call started before the first await, and every mount awaits the same
promise (#187), as Settings › GitHub does.

## pullIssues

A person's sync, the same as Sync now, so the issues of a repository linked here arrive
before the board opens. Rounds until GitHub has no more pages, at most
`SETUP_ROUNDS`.

## listRepos

The repositories the installation lets Flowline read, each with GitHub's count of what
is open on it (`open_issues`, issues and pull requests together), so the step says how
much an import brings before it runs.

## linkRepo

Links the repository to the first project, which starts it importing (#291 item 12).
With the switch off it turns importing off again and pulls nothing; with it on it
pulls at once. Answers what went wrong, or "".

## saveTests

Saves setup's test command on the agent of the step that opens a pull request, checked
first by `commandsProblem`, with the commands saved before kept after it. It answers
what went wrong, or `""`; an empty field saves nothing.
