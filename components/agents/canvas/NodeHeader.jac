"""A canvas node's header, which is also the handle the node is dragged by."""

def:pub NodeHeader(
    title: str,
    fixed: bool,
    x: float,
    y: float,
    onSelect: Callable[[], any],
    onMove: Callable[[float, float], any],
    onDropped: Callable[[], any],
) -> JsxElement;
