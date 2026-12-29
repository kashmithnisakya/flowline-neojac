"""The lane view's label column: each role's name and who holds it, pinned while the
lanes pan under it."""

def:pub LaneLabels(
    rows: list[dict[str, any]],
    left: float,
    width: float,
    onHover: Callable[[str], any] = None,
) -> JsxElement;
