# retire

The first half of dropping the people and review archetypes (#199). A
type the program no longer declares stops the server from starting while
rows of it are kept, so this release removes the rows and the next one
drops the declarations. Fields need no such step: a removed field is
ignored on rows that still hold it.

## retire_in

One workspace: each `Member` (under the `Members` box, and any left on the
root from before the boxes), then the box, then each role's
`Responsibility`. Removing a member takes its `AssignedTo`, `By`,
`OnProject` and `HasRole` edges with it, and each of those has a member at
one end. Old deletes never left these rows elsewhere: members were only
archived, and a responsibility was deleted as a node.

## retire_people

Runs as the server starts, then daily, over every account's root. A
workspace with nothing left costs two reads. A workspace that fails is
logged and skipped, and the next run tries it again; the rest still go.
Removed with the declarations in the next release.
