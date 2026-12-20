# Checklist

The task sheet's checklist: add, check, rename and remove, each written at
once through its own walker rather than on Save, so a sheet save can never
clobber it. Mount it keyed by task id; `onChange` gets the task view each
write reports, so the page can refresh its row.

It reads as part of the document (R14 of the polish audit): a heading with
"2 of 4" beside it, one hairline row an item (`ChecklistRow`) and an
"+ Add item" row last (`ChecklistAdd`), with no progress bar and no bordered
field.

## ChecklistEditor

Every write reports the task view; take its checklist and pass it up. One
write at a time: `busy` holds the next until this one is in.
