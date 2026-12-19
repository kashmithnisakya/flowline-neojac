"""One node on an agent's canvas: one of the agent's settings, dragged by its header and picked by a click."""

def:pub CanvasNode(
    item: dict[str, any],
    title: str,
    text: str,
    fixed: bool,
    selected: bool,
    onSelect: Callable[[], any],
    onMove: Callable[[float, float], any],
    onDropped: Callable[[], any],
) -> JsxElement;
