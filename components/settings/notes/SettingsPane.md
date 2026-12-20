# SettingsPane

It reads the workspace once through `loadWorkspace` (the app's minute-long
cache) and hands the Projects, Flow line & roles and GitHub sections their
lists, as the Workspace page did. A section's write calls `forgetWorkspace()`
and then `onChanged`, which reads again.

The window keys the pane by section, so only the open section is mounted:
GitHub starts only when it is opened.
