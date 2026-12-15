# SidebarProjects

The sidebar's projects with their open counts, the scoped one marked while a
project page is open. Drawn from the workspace cache the page fills (never a
read of its own); a pick scopes every page, moving to the board from elsewhere.
A count follows a task write at once because the writer calls
`recountProjects()` in `lib/workspace`, which refreshes that cache.
The "+" opens the Workspace page's Projects section on its New project dialog:
a `flowline:new-project` event when that page is open, `?new=1` otherwise.
