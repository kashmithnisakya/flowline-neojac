"""The flow line toolbar's edit actions: add a step, and the menu that renames or deletes the whole line."""

def:pub EditActions(
    disabled: bool = False,
    onAdd: Callable[[], any] = None,
    onRename: Callable[[], any] = None,
    onWipe: Callable[[], any] = None,
) -> JsxElement;
