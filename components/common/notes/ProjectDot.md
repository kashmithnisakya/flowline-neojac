# ProjectDot

A project's colour as a 10px rounded square, the only place a project
colour is allowed to appear, from a muted eight, so two projects next to
each other never read as the same thing.

## projectDot

The fill class for the nth project.

## projectTone

A project's place in the order it was made (`created_at`, then name, then
jid, the order `defaultProject` reads) among every project in the workspace's
cached view, archived ones too, else among the list given. A new project
takes the next colour and the others keep theirs: by a list's own order they
moved whenever one was added (#15), and the sidebar and a page's title could
disagree.
