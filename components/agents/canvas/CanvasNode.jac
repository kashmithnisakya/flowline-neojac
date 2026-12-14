"""One node on an agent's canvas: dragged by its header and connected through the ports on its sides."""

def:pub CanvasNode(
    item: dict[str, any],
    title: str,
    text: str,
    tag: str,
    selected: bool,
    state: str,
    linking: bool,
    onSelect: Callable[[], any],
    onMove: Callable[[float, float], any],
    onDropped: Callable[[], any],
    onOut: Callable[[], any],
    onIn: Callable[[], any],
) -> JsxElement;
