# Projects

Projects group tasks and repos. Every task lives under exactly
one project, so a workspace needs a project before it can create work.
Source: `services/projects/projects.jac`.
{ .fl-lede }

::: walker ListProjects

**Reports** one list of raw [`Project`](../concepts/data-graph.md#project) nodes
sorted by name, archived projects included. A workspace with no projects
reports `[]` and creates nothing. The client also calls it after a task write
that can change a project's open count (`task_total - done_total`), so the
sidebar's number follows without a reload.

```json title="reports"
[
  [
    { "__jid": "<project-id>", "name": "Docs site", "description": "", "active": true },
    { "__jid": "<project-id-2>", "name": "Mobile app", "description": "iOS first", "active": false }
  ]
]
```

::: walker SaveProject

An empty `project_id` creates a project; otherwise the addressed project is
updated.

**Reports** the saved `Project` node.
**No-op when** the name is blank after trimming, or `project_id` is set but
unknown or foreign (it never falls back to creating).
**Notes** saving never changes `active`, so it does not un-archive, and names
are not required to be unique.

```bash
curl -X POST $API/services.projects.projects/SaveProject -H "Authorization: Bearer $TOKEN" \
  -H "Content-Type: application/json" \
  -d '{"fields": {"name": "Docs site", "description": "The public docs"}}'
```

::: walker ArchiveProject

**Reports** `{"archived": "<project id>"}`.
**Side effects** sets `active = false` and nothing else: tasks and repo links
stay. An archived project refuses new tasks
(`CreateTask`) and new repos (`AddRepo`); its existing tasks still show on the
board. No walker un-archives.

::: walker SetMainRepo

Names the repository that agents, and a chat with the repository, read for a task
that came from no GitHub issue. It matters on a project with two or more; a
project's only repository needs no naming.

**Reports** `{"ok": true}`.
**Refuses** `not_found` when `repo_id` is not one of the project's own
repositories, and does nothing for an unknown or foreign project.
**Notes** saved on the project as `main_repo`. Removing that repository, or
connecting it to another project, leaves the project with no main one.

::: walker SetOnItsOwn

Turns "Runs on its own" on or off for a project. On, every coding run on its tasks
runs with nobody watching: its asks are refused at once rather than put to a person,
an edit run pushes without a hold, and the run ends by giving a verdict
(`finish_step` on [`/mcp`](mcp.md)) that moves the task along the arrow it names. The
verdict's comment goes on the task's GitHub issue, and a task that reaches Done closes
its issue whether or not the repository closes issues itself.

**Reports** `{"ok": true, "on_its_own": ...}`, and nothing for an unknown or foreign
project.
**Notes** saved on the project as `on_its_own`, off for every project until a person
turns it on. Turning it on names the verdicts on the Software team line's arrows of a
workspace seeded before verdicts, once.

## Lookup base

The base the jid-addressed walkers above extend: it resolves the id, checks ownership and only then visits. It is not an HTTP endpoint.

::: walker find_project h3
