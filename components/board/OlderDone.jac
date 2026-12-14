"""The Done group's footer: opens the Done history older than the board's window and pages through it."""

def:pub OlderDone(
    total: int,
    showing: bool,
    shown: int,
    more: bool,
    loading: bool,
    onToggle: Callable[[], any],
    onMore: Callable[[], any],
) -> JsxElement;
