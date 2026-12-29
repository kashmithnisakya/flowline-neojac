"""The quiet buttons under the task sheet's properties: one per empty, hidden field,
each revealing its row."""

def:pub AddFields(
    labels: list[list[str]], onReveal: Callable[[str], any]
) -> JsxElement;
