"""The flow line toolbar's edit actions: add a step, tidy the layout, and the menu that renames or deletes the line."""

def:pub EditActions(
    disabled: bool = False,
    onAdd: Callable[[], any] = None,
    onTidy: Callable[[], any] = None,
    onRename: Callable[[], any] = None,
    onWipe: Callable[[], any] = None,
) -> JsxElement;
