"""The question asked once before something that cannot be taken back: an archive, a delete, a disconnect."""

def:pub ConfirmDialog(
    open: bool,
    title: str,
    body: str,
    confirmLabel: str,
    busy: bool,
    onConfirm: Callable[[], any],
    onOpenChange: Callable[[bool], any],
) -> JsxElement;
