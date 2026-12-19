"""The flow line as a diagram: step nodes over the transitions between them, with every gesture handed to the page."""

import from "react" { useEffect }

glob AI_CHIP_H: float = 28.0,
     NODE_CHROME: float = 48.0,
     CHIP_FONT: str = "12px 'Geist Variable', Arial, sans-serif",
     NAME_FONT: str = "600 13px 'Geist Variable', Arial, sans-serif",
     META_FONT: str = "12px 'Geist Variable', Arial, sans-serif",
     CHIP_MIN_ZOOM: float = 0.36;

glob MEASURE: dict[str, any] = {"ctx": None, "cache": {}};
def textWidth(text: str, font: str, perChar: float) -> float;

def clearMeasure;
def bandAnchors(anchors: list[list[float]], lo: float, hi: float) -> list[list[float]];

def:pub FlowCanvas(
    steps: list[StepView],
    live: dict[str, list[float]] = {},
    selectedId: str = "",
    zoom: float = 1.0,
    panX: float = 0.0,
    panY: float = 0.0,
    lanes: list[dict[str, any]] = [],
    laneOf: dict[str, str] = {},
    laneCols: dict[str, int] = {},
    laneLabelW: float = LANE_LABEL_W,
    stepTitles: dict[str, list[str]] = {},
    canvasRef: Ref[any] = None,
    layoutRef: Ref[any] = None,
    viewportRef: Ref[any] = None,
    onSelect: Callable[[str], any] = None,
    onCanvasClick: Callable[[], any] = None,
) -> JsxElement;
