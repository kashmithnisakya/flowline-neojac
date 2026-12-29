"""The task sheet's foot, shown only with unsaved edits: Save, or what to do with the
edits before leaving."""

glob FOOT: str = "shrink-0 border-t px-4 py-3 "
    "pb-[calc(0.75rem+env(safe-area-inset-bottom))]";

def:pub SheetFooter(
    switchLabel: str,
    canSave: bool,
    saving: bool,
    onSwitch: Callable[[bool], any],
    onStay: Callable[[], any],
    onDiscard: Callable[[], any],
    onSave: Callable[[], any],
    closing: bool = False,
) -> JsxElement;
