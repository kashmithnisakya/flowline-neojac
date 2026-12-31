"""A setup step's buttons: what it does, its skip, and Back."""

def:pub StepFoot(
    act: str,
    busy: bool,
    onAct: Callable[[], any],
    skipLabel: str = "",
    onSkip: Callable[[], any] = None,
    onBack: Callable[[], any] = None,
) -> JsxElement;
