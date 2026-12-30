# layout

flowline - root layout. App pages get the left sidebar at md and up, and a
header over a bottom tab bar below it; the ⌘K palette and the chat (docked at
1280px and up, a sheet below) sit over both. /setup gets the setup bar only.
Login state and the cached workspace name are read at render, so the first
render is the real chrome and a page mounts once.

Implementations for the root layout.

## Shell

Not `themePref`: its generated setter would shadow the imported
setThemePref (issue #131). `wide` docks the chat; `narrow` is below md.

Capture runs ahead of the router's own listener, which renders the new page.

Every page but the landing page and sign-in needs a session: without a
stored token the layout draws nothing and goes to /login. The token is
read at render, not from `loggedIn`, so a session that ended on this page
is seen at the next render.

A new page opens at its top. Before paint and before the page's own effects,
so a section's deep link still lands; Back and Forward keep what the browser
restores. Instant, because the page's scroll-behavior is smooth.

Leaving /setup rereads the name the wizard just saved.

Settings is a window over the page and changes no address, except on
/workspace and /github, which open it for old links and the GitHub App. A
path change to any other page closes it, so a link inside it needs no close
of its own (a close there would step history back under the link). An install
that began in setup comes back to /github too, and goes on to setup's GitHub step
instead of opening the window (`backToSetup`, #291 item 10).

New project is one dialog the layout keeps (`NewProject`, #291 item 9):
`showSettings` answers the ask `new` on Projects with it instead of the window, so
every door opens it over the page it is on. A saved project closes the window
too, is picked, and opens on the board; a dialog closed on /workspace leaves that
address the way the window does (`leaveSettingsAddress`).

## Shell.loadMe

The organization name and the signed-in identity, through the one
account read of this page load (lib/session.jac's fetchMe).

A dead token ended the session inside fetchMe: nothing to show, so an
app page goes to sign-in. Flipping `loggedIn` here would remount the page
under it (the login page lost its note).

An email first, then any other login value, then the SSO provider.
