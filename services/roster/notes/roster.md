# roster

Roster walkers: roles and GitHub repos. The member walkers left with the
people (#194), and the stored members with #199. The role walkers visit the
Roles box: the traversal from the caller's root is the isolation. Repos hang off the root and stay there.

------------------------------------------------------------------- roster

-------------------------------------------------------------------- roles
Roles are Flowline's (#193): `SeedWorkspace` makes them, and nothing here
renames, deletes or adds one. A step's `owner` holds the role's NAME.

## AddRepo.full_name

Creates (or reuses) the repo node under root and points the given
project at it. A project is required: the sync files every issue it
finds under the repo's project, and a task always has one. Re-adding
with another project moves the repo there. Moved into a project whose
other repo opens issues for new tasks, it stops doing so (`auto_issue`).

## AddRepo.add

The client normalizes pasted URLs, but the walker is the endpoint
anyone can call, and this name later lands in an api.github.com
path. Reject anything that is not plainly "org/repo".

## RemoveRepo.remove

The repository is deleted from its own entry, as `here`, once the root has resolved it
and checked `owned`. A `del` of the node the root resolved answered "deleted" and kept
the row on exojac 0.8.8 (#291 item 13 found it), as a delete of a visited node does not.
