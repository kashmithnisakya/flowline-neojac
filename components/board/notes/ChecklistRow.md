# ChecklistRow

One item of the task sheet's checklist, on a hairline (R14 of the polish
audit). A done item's text is struck through in the tertiary ink. The text is
a button that turns into a line to rename it in place; the remove button
waits for hover or focus, and always shows where the pointer cannot hover.

## ChecklistRow

Enter and the blur that follows both land in `rename`; only the first one
writes, and an unchanged name writes nothing. Escape drops the rename; the
sheet keeps itself open for that Escape (`data-checklist-rename`).
