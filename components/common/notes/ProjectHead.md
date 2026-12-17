# ProjectHead

The header every project page shares: the project's name, its three views as
tabs (a tab is a route, so a view keeps its own address) and the page's actions
on the right.

With `lined`, the children are the page's step line. They sit in a strip of
their own under the header (`.line-strip`), a sibling of it and not a child, so
the strip can stay pinned for the length of the page and not only of the
header. The strip keeps its height while the line is still loading. Without
`lined` the header closes with a hairline and draws no children.

Below lg the project's name is the phone header's (`PhoneProject`), so this
draws the tabs alone, as a segmented control 44 px tall with the page's icons
beside it, and the line as a thin strip.
