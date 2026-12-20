# SheetHead

The task sheet's top bar: the route through this step, Move, a menu for the
rarely used actions (Change project, Delete task), and Close.

## SheetHead

Change project (onProject) and Delete task (onDelete) report the pick, and
the menu reports when it has closed (onMenuClosed): the sheet acts between
the two, never from the item itself. A page that passes no onProject gets no
Change project item.
