"""A step header's title: the step's status icon, its name, and its count or a word in
the count's place."""

def:pub StepHeadName(
    label: str, color: str, kind: str, count: int, note: str = ""
) -> JsxElement;
