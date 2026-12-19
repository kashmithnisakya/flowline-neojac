"""The question asked before AI responsibilities are turned on: what will leave this server."""

def:pub ConsentDialog(
    open: bool,
    saving: bool,
    onOpenChange: Callable[[bool], any],
    onConfirm: Callable[[], any],
    onClosed: Callable[[Event], any],
) -> JsxElement;
