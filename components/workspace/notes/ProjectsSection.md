# ProjectsSection

Settings › Projects: a list and New project (#291 item 13). A row opens the project's
own Settings tab (`/project?id=`), which holds its repositories, their switches, Runs on
its own, Rename and Archive; the path change closes the window. The open count is the
tallies a project carries (total minus done), so a row needs no count call.

New project is the layout's one dialog (`NewProject`, #291 item 9): the add row and the
table's empty state ask for it with `openSettings("projects", "new")`.
