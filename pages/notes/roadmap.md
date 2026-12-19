# roadmap

flowline - Roadmap (/roadmap): one project's work, each task a bar from its
start to its due date, grouped by step in the board's column order. It opens on
"Fit": the whole weeks from the first dated task to the last, which the server
works out (a window asked for without dates), since the rows it sends are only
those inside a window and the page cannot see past them. A bar opens the board's task sheet in place.

Implementations for the Roadmap page.

------------------------------------------------------------------ columns
The board's column rules, so the groups and the sheet's Step select say
what the board shows. Without a flow line the six statuses stand in.

-------------------------------------------------------------- task dialog

## LEAD_WEEKS

A window set on today starts two weeks before this one, or one when it is four
weeks long. Earlier and Later move it by STEP_WEEKS, at most half of it, so some
of what was on screen stays.

## aroundToday

The first day of a window of so many weeks that is set on today.

## underSm

Under 640 px the page lists the weeks (RoadmapAgenda) and draws no grid. Read
at render, so the first frame is already the right one.

## RoadmapPage

The workspace read has landed, so the line bar names the real steps.

Only the newest fetch may paint: window and project changes race.

The sidebar (or the title's menu) moved every page to another project.

The list under 640 px counts what is late in its own Past due header, so the
toolbar's summary leaves that count out there.

The empty state names why these weeks are blank and the one fix.

## RoadmapPage.loadShared

One read for the projects, roster, flow line and roles, fired beside
RoadmapSnapshot. A picked project that is gone or archived falls back
to the default one; with no project at all there is nothing to load.

## RoadmapPage.firstDay

The weeks on screen: what the server fitted, or what was picked. A picked
window moves at once and its rows follow; a fitted one is known when it lands.

## RoadmapPage.stepWindow

A step, or Today, keeps the size on screen and lets go of the fit.

## RoadmapPage.pickSize

A size is set on today while today is on screen, else on the first week shown.

## RoadmapPage.stepGroups

The rows in one group per column, in column order, empty ones left out.

## RoadmapPage.weeksView

The weeks as a list under 640 px and as the grid from there up. One of the two
is mounted, so a task's row is in the page once.

## RoadmapPage.closeTask

Closing hands focus back to the row that opened the task, so a keyboard user
keeps their place. The dialog does not restore it on its own.

## RoadmapPage.replaceRow

A checklist write reports the task's fresh view; the roadmap row takes it.

## RoadmapPage.absorbDetails

The sheet's GetTask hands the open task's notes to the form.

## RoadmapPage.setTaskField

A computed key does not survive a dict-literal spread.

## RoadmapPage.saveTask

Assigning people who are not on the task's project pulls them in.
