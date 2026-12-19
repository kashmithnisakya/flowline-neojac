"""The board's filter facets drawn together: three columns in the popover, two in the phone's sheet."""

def:pub facetOf(
    key: str,
    label: str,
    value: str,
    options: list[list[str]],
    onChange: any,
    col: int,
    tally: any,
    spare: list[str] = [],
) -> dict[str, any];

def:pub FilterPanel(
    facets: list[dict[str, any]], narrow: bool = False, children: any = None
) -> JsxElement;
