"""The flow line's view pills: List or Diagram on a phone, and Flow or Lanes."""

glob LAYOUTS: list[dict[str, str]] = [
         {"value": "flow", "label": "Flow"},
         {"value": "lanes", "label": "Lanes"},
     ],
     PHONE_VIEWS: list[dict[str, str]] = [
         {"value": "list", "label": "List"},
         {"value": "diagram", "label": "Diagram"},
     ];

def:pub ViewSwitches(
    narrow: bool = False,
    showList: bool = False,
    phoneView: str = "list",
    lineView: str = "flow",
    onPhoneView: Callable[[str], any] = None,
    onView: Callable[[str], any] = None,
) -> JsxElement;
