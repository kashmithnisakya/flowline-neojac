"""The flow line view: stations left to right in the board's order, its arrows as lines, arcs and hooks."""

import from "react" { useEffect }

def:pub FlowLine(
    steps: list[StepView],
    order: list[str],
    selectedId: str = "",
    panX: float = 0.0,
    panY: float = 0.0,
    room: float = 0.0,
    frameW: float = 0.0,
    canvasRef: Ref[any] = None,
    layoutRef: Ref[any] = None,
    viewportRef: Ref[any] = None,
    onSelect: Callable[[str], any] = None,
    onCanvasClick: Callable[[], any] = None,
) -> JsxElement;
