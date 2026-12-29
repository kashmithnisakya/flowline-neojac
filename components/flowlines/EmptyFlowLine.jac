"""The flow line page with no steps: what Flowline sets up, and the one button that
seeds it."""

def:pub EmptyFlowLine(
    busy: bool = False, onSeed: Callable[[], any] = None
) -> JsxElement;
