"""The board's Filter menu: a submenu per facet showing its current value, and Clear."""

def:pub optionLabel(options: list[list[str]], value: str) -> str;

def:pub FilterMenu(
    facets: list[dict[str, any]], picked: int, anything: bool, onClear: Callable[[], any]
) -> JsxElement;
