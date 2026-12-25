"""The flow line page's toolbar: Set by Flowline, the view switches and a hint on the left, the lanes' zoom on the right."""

glob HINT_VIEW: str = "Click a step to see its work.",
     SET_NOTE: str = "Flowline sets this flow line. It cannot be changed here.";

def:pub FlowToolbar(
    narrow: bool = False,
    showList: bool = False,
    phoneView: str = "list",
    lineView: str = "flow",
    zoom: float = 1.0,
    pending: bool = False,
    onPhoneView: Callable[[str], any] = None,
    onView: Callable[[str], any] = None,
    onZoom: Callable[[int], any] = None,
    onActual: Callable[[], any] = None,
    onFit: Callable[[], any] = None,
) -> JsxElement;
