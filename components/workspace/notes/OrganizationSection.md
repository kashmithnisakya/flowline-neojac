# OrganizationSection

Settings › General: the organization's name (the account profile, through
lib/session; the sidebar hears a rename as `flowline:org-renamed`). The way to
the Agents page left with R13: the sidebar has it.

## OrganizationSection

The sidebar's cached name fills the field at once; the profile read
then confirms it (and only replaces an untouched draft).

A cleared name is never saved, so the field says so ("Name can't be
empty.") with Save off, and Cancel puts the saved name back.

## OrganizationSection.save

The sidebar reads the name once, when the shell mounts. Tell it
instead of asking the person to reload (contract C3).
