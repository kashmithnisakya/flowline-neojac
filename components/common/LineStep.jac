"""One step on the step line: its status icon, name and count as a button, over a track its load fills."""

glob LOAD_FLOOR: float = 6.0;

def:pub loadShare(count: int, peak: int) -> float;

def:pub LineStep(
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
