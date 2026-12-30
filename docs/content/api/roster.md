# Roles and repos

The roles a workspace's flow line names and the repos attached to its projects.
A workspace tracks no people: a task's role is its step's owner (#194).
Source: `services/roster/roster.jac`.
{ .fl-lede }

## Roles

::: walker ListRoles h3

**Reports** one list of [`RoleView`](types.md#roleview) sorted by
`sort_order`. With no roles yet, `[]`.

Flowline gives every workspace its four roles with the flow line
(`SeedWorkspace`), and no walker adds, renames or deletes one (#193). Each
step names the role that owns it, and the board shows that role on the step's
tasks.

## Repos

::: walker ListRepos h3

**Reports** one list of [`RepoView`](types.md#repoview) sorted by `full_name`.

::: walker AddRepo h3

Attaches `owner/repo` to a project. The GitHub sync files that repo's issues
under this project. A repository added new starts with `auto_sync` and `auto_done`
on and every switch that writes to GitHub off; one added again keeps its switches.

**Reports** the [`RepoView`](types.md#repoview).
**No-op when** `full_name` is not exactly `owner/repo` (alphanumerics and
`-_.`, each part at most 100 characters), or the project is missing, foreign or
archived.
**Side effects** reuses an existing repo with the same name; adding it with a
different project **moves** it there. Existing tasks do not move.

::: walker RemoveRepo h3

**Reports** `{"deleted": "<repo id>"}`.
**Side effects** deletes the repo and its project link. Tasks keep their GitHub
fields, and the GitHub installation is untouched.
