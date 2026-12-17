"""The step line below lg: one thin strip of every step's load, which a tap opens as a menu of the steps."""

def:pub StepStrip(
    keys: list[str],
    labels: list[str],
    kinds: list[str],
    colors: list[str],
    counts: list[int],
    ai: list[bool],
    peak: int,
    current: str,
    onPick: Callable[[str], any],
) -> JsxElement;
