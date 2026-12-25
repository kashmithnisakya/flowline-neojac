# FilterMenu

The board's Filter button and its popover: every facet as a list with counts
(`FilterPanel`), then a foot with what can be typed into the search instead,
the board's count and Clear. It stays open while values are picked, so a role
and a priority are three clicks, and Escape gives the focus back to the button.
Each facet is a dict: `key`, `label`, `value`, `options` and `rest` as
[value, label], `counts` and `restCounts` beside them, `onChange` and `col`.

The typed example names the first role on the list by its first word, so it
works as written.
Clear is `aria-disabled` with nothing to clear, not `disabled`: a button
disabled while it holds the focus drops the focus to the page, and the next Tab
would leave the popover.

## optionLabel

The label a value shows under, from an options list of [value, label].
