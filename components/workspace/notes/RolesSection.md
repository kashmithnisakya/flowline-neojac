# RolesSection

Roles: the link between people and the flow line. Each row says who holds
the role (assigned right here), which steps name it as their owner and what AI
it has (the AI page edits that), and renames or deletes it from its own menu.
The lists are the page's; a write here refetches through the page's own loader.

Implementations for the Roles section.

## RolesSection

The add row is open while this is set, with its own drafts.

Name of the role being renamed in place, with the drafts the inputs
bind to. Empty means nothing is being edited.

Managed roles first, in their stored order, then any free-text role
still held by someone. One list drives the rows.

## RolesSection.refresh

After a write here: drop the cached view and let the page reload its
lists, so the section and the page never disagree.

## RolesSection.addRole

`must_be_new`, so a name some role already has (in any case) is refused and
the form stays open with the reason under the name, naming the role as it is
spelled. The server decides, so a role a colleague added a moment ago counts
too. The reason goes once the name changes (#36).

## RolesSection.setHolders

Only the people whose membership of this role changed are written, and
each one keeps every other role they hold.
