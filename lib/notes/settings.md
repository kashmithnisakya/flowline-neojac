# settings

The Settings window (R13 of the polish audit) is one modal over whatever page is
open. The layout hosts it; anything opens it with `openSettings(section, ask)`,
which sends `SETTINGS_EVENT`. Opening it in the app changes no address.

## SETTINGS_PATHS

`/workspace?tab=<section>` and `/github` still work: their page draws the
Overview and opens the window on the section the address names
(`askedSettings`), and closing the window there moves to `/overview`. The GitHub
App's callback is `/github`, so a section that writes the address (GitHub's list
view) does so only on one of these paths (`onSettingsAddress`).

## settingsLink

The layout's capture-phase click listener. A plain click on a link to one of
`SETTINGS_PATHS` opens the window on the section it names instead, so a link
written as `/workspace?tab=projects` (the roadmap's empty state, the Overview's
checklist, a lane's role) does not swap the page under the window. A click with
a modifier, or a link to a new tab, keeps the address.

## OLD_TABS

The names the Workspace page used, so an old link lands on the section that took
their place.

## MOVED_TABS

The AI section and the Agents page's old Key and Models tabs, which became the
Agents page's Settings tab (#291 item 14). The layout and `settingsLink` send an
address that names one to `/ai?tab=settings`.

## ask

A one-shot request for the opened section. `new` on Projects is the one that does
not open the window: the layout opens its New project dialog over the page instead
(#291 item 9), and `settingsLink` reads it off a link's `?new=1`
(`NEW_PROJECT_LINK`), so every "Add a project" link opens the dialog in place.
