"""One value of a filter facet: its label, a tick while it is held, and how many loaded tasks have it."""

def:pub FacetRow(
    label: str, count: int, held: bool, at: int, stop: bool, onPick: Callable[[], any]
) -> JsxElement;
