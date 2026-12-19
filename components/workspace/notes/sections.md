# sections

The Workspace page's sections in rail order and how the address names one.
Browser-only helpers.

## askedSection

The section an address asks for, "" when it names none we know, which the
page reads as Organization. `?tab=people` lands there since #193 took People
out. /github and
a GitHub list's own `view` param both mean the GitHub section.

## currentFromAddress

Whether this address needs the GitHub section mounted from the first render.
