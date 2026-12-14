"""The lines between an agent canvas's nodes, each clickable so it can be selected and deleted."""

def:pub CanvasEdges(
    nodes: list[dict[str, any]],
    edges: list[dict[str, str]],
    selEdge: str,
    onEdge: Callable[[str], any],
) -> JsxElement;
