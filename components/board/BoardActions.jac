"""The board's header actions: Sync GitHub while connected, New task, and on a phone the
search and filters icon."""

glob ICON_BUTTON: str = "relative inline-flex size-11 shrink-0 items-center "
    "justify-center rounded-md text-text-secondary hover:bg-bg-hover "
    "hover:text-text-primary md:hidden";

def:pub BoardActions(
    ghConnected: bool,
    syncing: bool,
    syncNote: str,
    busy: bool,
    onSync: Callable[[], any],
    onNew: Callable[[], any],
    filtersShown: bool,
    filtersOn: int,
    onFilters: Callable[[], any] | None,
) -> JsxElement;
