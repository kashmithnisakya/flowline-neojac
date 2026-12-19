# workspace

flowline - Workspace (/workspace): every setting, one section at a time. A rail
picks the section and `?tab=<section>` names it. /github renders this page too,
since the GitHub App sends its install round trip there, on the GitHub section.

Implementations for the Workspace page.

## WorkspacePage

Projects and Roles render from these too: one workspace read on
mount, whichever sections the reader scrolls to.

Moves when a read lands, so the GitHub section's own lists can follow.

Read during the first render, so the rail and the deep link are right
from the first paint. Only this section is drawn.

An address that names a section shows it: on the first load, and when a
link elsewhere (the sidebar, the palette) asks for another. Rail clicks
only rewrite the URL, so they never come through here.

The sidebar's "+" asks for a new project: `flowline:new-project` while
this page is open, `?new=1` on the way in. Either shows the Projects
section and sets `askNew`, which the section answers by opening its dialog.

## WorkspacePage.loadAll

One read for the roster, projects, repos, the roles and the steps the Roles
section names. There is no People section (#193): nobody is added, edited or
archived here, and the roles are Flowline's, read only. The members are still
read for the Projects section's counts until item 4 (#194) takes people out.

## WorkspacePage.selectSection

Keep the section in the URL so it is linkable and survives a reload, but
replace rather than push: Back should leave the page. Any OAuth callback
params are dropped here too, which stops a refresh replaying a burned
install nonce. An address already on this section keeps its GitHub list.
