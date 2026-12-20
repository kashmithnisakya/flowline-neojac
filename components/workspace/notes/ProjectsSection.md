# ProjectsSection

flowline - Projects section of the workspace: create, rename, link a repo,
archive. The lists are the page's (one workspace read), and the open count
is the tallies a project carries (total minus done), so a row says how much
work is still standing without a count call.

Implementations for the Projects section.

## ProjectsSection

Open work per project from the tallies kept on every task write.

The GitHub sync never checks `active`, so an archived project with a
linked repository still receives issues; the confirm says so.

`askNew` is the page asking for the New project dialog (the sidebar's "+"):
the section opens it and answers `onAsked`, so the page drops the ask and a
remount does not open it again. It opens a tick late: opened in the window's
own mount, the dialog sat under the window and Escape closed both.

## ProjectsSection.refresh

After a write here: drop the cached view and let the page reload its
lists, so the section and the page never disagree.
