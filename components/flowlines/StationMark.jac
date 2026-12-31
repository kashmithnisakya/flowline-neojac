"""A station's mark on the flow line: one shape per step kind in the step's colour,
ringed while it is open."""

def:pub StationMark(
    kind: str, color: str = "slate", selected: bool = False
) -> JsxElement;
