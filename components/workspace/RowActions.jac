"""A row's overflow menu: an edit action, then the destructive one after a separator."""

def:pub RowActions(
    label: str,
    onEdit: Callable[[], any],
    onDanger: Callable[[], any],
    editLabel: str = "Edit",
    dangerLabel: str = "Archive",
) -> JsxElement;
