# projects

Project walkers. Each visits the Projects box or the addressed project
and works there: the traversal from the caller's root is the isolation, so
only a jid-addressed row needs the owned() check.

----------------------------------------------------------------- projects

## read_projects

Declared a pure read so the browser caches ListProjects; the walker body
holds nothing the effect pass cannot classify.

## ListProjects.start

A read never makes the box: no box, no projects.

## ListProjects.gather

Rows live in a local, never a `has` field: a walker's public fields
are serialised into the response beside the report.

## find_project.project_id

Lookup base: resolve the jid once, verify org parentage, then visit.
Resolution is NOT authorization.

## SaveProject.project_id

Empty project_id creates in the box; otherwise updates the addressed
Project.

## SaveProject.create

A new project's tallies and keys are exact at zero, so it is stamped
here and ensure_tallies / ensure_keys never load it.

## ArchiveProject.archive

active=False, tasks and history keep pointing at it.

## SetMainRepo.repo_id

The repository agents and the chat read for a task that names none, on a project
with two or more (#222). It must be one of the project's own now. Removing or
moving the repository later leaves a jid that matches none, which reads as unset.

## SetOnItsOwn.on_its_own

Whether the project's tasks flow on their own (#276): its coding runs are told to give
a verdict, run unwatched, and push with no hold. Turning it on calls `ensure_verdicts`,
so the arrows name their verdicts before the first run is claimed.
