"""One labelled row of chips in the arrow editor."""

def:pub EdgePicks(
    label: str, picks: list[dict[str, str]], value: str = "", onPick: Callable[[str], any] = None
) -> JsxElement;
