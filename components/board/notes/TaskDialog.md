# TaskDialog

The task sheet: a right-side Radix dialog (full screen below sm) with the
route, title, the properties in use, the AI runs, notes, checklist and travel.
It reads as the task, not a form (R14 of the polish audit): a 22 px title
edited in place, notes and a checklist with no bordered field, and the same on
a phone. The page owns the form dict and UpdateTask overwrites every field, so
every property goes out on Save. Modal unless the page opts into `beside`
and there is room to dock it.

## PRIORITIES

A legacy status column's colour, by the kind its status maps to.

Targets whose letter keys belong to a select or menu, not the sheet.

Fields compared with the opened copy to tell whether Save is worth showing.
`status` is not among them when the page moves at once (onMove).

A hidden field's chip: [field, label]. A row shows once it has a value.

DOCK_MIN is the narrowest `<main>` the sheet docks beside: a 1280 px window
less the sidebar. Under it the list would keep too little room for a title
and Role.

## docksBeside

Whether there is room to dock, read from `<main>` at render so the sheet
never mounts modal and then turns into a pane.

## TaskDialog

The board's columns, as parallel key/label lists: a column is a
flow line step (keyed by its jid) or a legacy status (keyed by itself),
so the sheet always offers exactly what the board shows.
"Step 3 of 8" counts these keys, never `steps`, which comes in the order the
steps were made (#41).

The flow line: step colours, transitions for the Move menu and the
breadcrumb, and the lanes picture at the foot of the sheet.

Sub-issue family of the open card, resolved by the caller from rows it
already holds. onOpenTask jumps the sheet to another card of the family.

The Project field draws the picked project's name itself, in a span that
can shrink: the select's own value is a flex box, which clips a long name
with no ellipsis. The whole name is the field's title.

The open task's id; without one the checklist and history stay hidden.
The sheet loads the task's notes and checklist itself (GetTask, a list
row carries neither) and hands the view to `onLoaded`, which seeds the
page's form notes. Checklist edits write at once, not on Save, and each
reports the task view to `onChecklist` so the page's row keeps count.

Move now (the board): the sheet's Move menu calls this with a column
key. Without it a pick only sets the Step field, applied on Save.

The task's created_at, the start of its travel history, and a key that
changes when the task does (its updated_at) so the history refreshes.

The linked pull request's GitHub state (open, draft, merged, closed).

Beside the page: where there is room the sheet docks as a full-height pane
with no scrim, and the page stays usable. Only for a page that guards
unsaved edits through switchLabel. `onDock(True)` asks the page to keep
`--task-pane` free while the pane is docked, `onDock(False)` gives it back.

The page wants to open something else over unsaved edits: the footer
asks, onSwitch(True) saves first, onSwitch(False) discards, onStay keeps.

The page's own record of the task as saved (the board's baseForm), for a page that writes to the task while the sheet is
open: a move's hand-off, the hand-off dialog. Without them the sheet
compares with the form as it opened.

Which repo a new issue goes in when the project tracks several. Notes
open rendered once written; pendingAction marks which button started
the shared `saving` flight. rightPx keeps the sheet off the docked chat
column; mainW re-renders this when `<main>` changes width.
`checklist` and `detailsFor` (the task whose notes and checklist are
loaded, "" while GetTask is out) are the sheet's own; `failedFor` is the
task whose load failed, and `loadRef` drops a late answer for a task
the sheet has since left.

Optional rows revealed by their chip while this task is open, and the
form as it opened (notes arrive with GetTask), for the Save footer.
`projectOpen` is the Project picker's own open state, and `projectAsks`
counts "Change project" picks from the ••• menu: the picker opens in an
effect, once the row it hangs from has been drawn.

The open task's notes and checklist, one GetTask.

A checklist write reports the task's fresh view: the items stay here,
the view goes up so the page's row shows the new counts.

An AI run settled: fetch the task again so the page's row drops its chip.
Only the row goes up; the form keeps whatever is being edited.

`<main>` changes width with no render here (a window resize, the chat docking),
so a ResizeObserver re-reads it; writes only on a change.

The page hears whether the pane is docked in a layout effect, so its room
is kept before the first paint with the pane on it.

The unsaved-changes question takes focus so a key or a click on a card
is answered where it was asked; once answered, focus returns to the sheet.

A stale pick from a previous project must not reach the walker.

An existing task's notes and checklist come from GetTask; until they
are in, Save stays off, or it would write empty notes over the real ones.

The columns' colours and where this task stands on the route.

Beside the step: the role that owns it ("Building · Model Pilot Engineer");
which step of how many is the field's tooltip. Beside an overdue date: how
late it is, both in red, unless the task is on a done step.

A row shows when its field holds a value or its chip was pressed.

Worth a footer: a field differs from how the sheet opened. The notes
compare against what GetTask loaded, and a sheet whose page moves at once
has no pending step.

M opens the move menu only for keys the sheet itself receives: React
bubbles portalled select, menu and popover keys here too, and a select
trigger takes letters as typeahead, so those keys are left alone.

Keyboard users land back on the card they opened, when the page has one.

Escape answers an open unsaved-changes question with "keep editing". In
a field outside the sheet (the board's title filter) it is that field's.

Docked only while there is room: in a smaller window, or with the chat docked
in one under 1640 px, the sheet covers the board at full height behind a
scrim (full screen on phones) and traps focus like any modal.

Only Close, Cancel, Save and Escape close it. A click on
the page goes to the page, which asks before it swaps.

Delete task only records the ask. The question opens once the menu has
closed, or the menu's unmount pulls focus out of it. It sits beside the
sheet's content, so its keys never reach the sheet, and closing it
unanswered puts focus back on the menu's button. Change project records its
ask the same way, then shows the Project row and opens its picker.

Escape in a checklist line (a new item or a rename) is the line's: it closes
the line, not the sheet.
