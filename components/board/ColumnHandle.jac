"""The resize grip on a board column's right edge: a drag or the arrow keys change that column's width."""

def:pub ColumnHandle(
    label: str,
    width: int,
    lo: int,
    hi: int,
    onResize: Callable[[float, bool], any],
    onFit: Callable[[], any],
) -> JsxElement;
