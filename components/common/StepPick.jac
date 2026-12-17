"""One step in the menu the phone's step strip opens: its icon, name, load and count."""

def:pub StepPick(
    stepKey: str,
    label: str,
    kind: str,
    color: str,
    count: int,
    peak: int,
    current: bool,
    ai: bool,
    onPick: Callable[[str], any],
) -> JsxElement;
