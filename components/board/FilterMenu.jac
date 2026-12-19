"""The board's Filter button and its popover: every facet side by side with counts, a typing hint and Clear."""

def:pub optionLabel(options: list[list[str]], value: str) -> str;

def:pub FilterMenu(
    facets: list[dict[str, any]],
    picked: int,
    anything: bool,
    countLabel: str,
    open: bool,
    onOpenChange: Callable[[bool], any],
    onClear: Callable[[], any],
) -> JsxElement;
