# EditResponsibility

The editor for one responsibility a role holds, opened from the line under the role's
name in the table: its form, the save and the removal. Every write reloads the page's
settings through `onChanged`.

The table mounts it with a key that changes on every open, so the form starts from
the responsibility as saved and an edit that was cancelled does not come back.

## EditResponsibility.setField

A computed key does not survive a dict-literal spread: copy, then set.

## EditResponsibility.remove

The settings are read again before the dialog closes: the line that opened it is
gone by then, so focus goes to the role's switch and is not dropped with the line.
