"""The arrow editor's buttons: delete the arrow, or cancel or save the draft."""

def:pub EdgeActions(
    onSave: Callable[[], any] = None,
    onCancel: Callable[[], any] = None,
    onDelete: Callable[[], any] = None,
) -> JsxElement;
