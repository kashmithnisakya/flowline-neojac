# PickMenu

The one dropdown of the agent dialog, the canvas inspector and the limits
card. Each of them drew a plain `<select>` until #91, which the browser
dresses in its own style beside the styled menus everywhere else.

`options` are rows of value and label. A row whose value is "" is a real
choice ("None", "The task's or its project's own"), and the registry Select
refuses an item with an empty value, so that row rides on `BLANK` and comes
back out as "". With no such row an empty `value` shows the `placeholder`.
