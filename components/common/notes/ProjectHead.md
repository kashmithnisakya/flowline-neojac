# ProjectHead

The header every project page shares, one row from lg up as a Mac app's
unified toolbar is (R12 of the polish audit): the project's name, its three
views as a segmented control (a tab is a route, so a view keeps its own
address), the page's `tools` (the board's Filter, saved sets, Display and
search), then the page's actions and the Chat button on the right. The
segmented control is a grey track with the current view raised on a card with a
hairline ring, never a shadow: only floating layers cast one.

With `lined`, the children are the page's step line. They sit in a strip of
their own under the header (`.line-strip`), a sibling of it and not a child, so
the strip can stay pinned for the length of the page and not only of the
header. The strip keeps its height while the line is still loading. Without
`lined` the header closes with a hairline and draws no children.

Below lg the project's name is the phone header's (`PhoneProject`), so this
draws the tabs alone, the same control 44 px tall with the page's icons beside
it, and the line as a thin strip. `tools` are drawn from md up; below md the
board keeps its search and filters behind their icon.
