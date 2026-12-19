# FilterSheet

The phone's filters: the same facets and counts as the popover (`FilterPanel`)
in a bottom sheet. The lists scroll; the count, Clear and Show tasks stay at
the foot. The Done checkbox sits under the right column, the short one.

Clear filters is always drawn, `aria-disabled` while there is nothing to clear,
as in the popover: taking it away on the press that used it would take the
focus with it.
