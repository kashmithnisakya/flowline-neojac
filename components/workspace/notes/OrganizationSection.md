# OrganizationSection

The organization's name (the account profile, through lib/session; the
header hears a rename as `flowline:org-renamed`) and the way to the AI page.

Implementations for the Organization section.

## OrganizationSection

The header's cached name fills the field at once; the profile read
then confirms it (and only replaces an untouched draft).

A cleared name is never saved, so the field says so ("Name can't be
empty.") with Save off, and Cancel puts the saved name back.

## OrganizationSection.save

The top bar reads the name once, when the shell mounts. Tell it
instead of asking the person to reload (contract C3).
