# NewProject

The layout mounts it once (#291 item 9). The sidebar's +, ⌘K's New project,
Settings › Projects and every "Add a project" link (`NEW_PROJECT_LINK`) ask for it
through `openSettings("projects", "new")`, so it opens over the page the person is on
and never moves them to Settings first. A saved project is read into the cached
workspace before `onCreated`, so the sidebar lists it as the board opens on it.
