"""The step line below lg: one thin strip of every step's load, which a tap opens as a menu of the steps."""

import from "react" { useEffect }

glob TAP: int = 44,
     TAKEN: str = "a, button, input, label, select, summary, [data-task-row]";

def underStrip(e: any) -> bool;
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
