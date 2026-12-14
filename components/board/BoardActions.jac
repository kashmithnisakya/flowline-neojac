"""The board's header actions: Sync GitHub while connected, and New task."""

def:pub BoardActions(
    ghConnected: bool,
    syncing: bool,
    syncNote: str,
    busy: bool,
    onSync: Callable[[], any],
    onNew: Callable[[], any],
) -> JsxElement;
