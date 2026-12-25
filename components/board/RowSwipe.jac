"""The actions a swiped board row slides over on a phone: Move, then Done where the task can still get there."""

def:pub RowSwipe(
    width: float, onMove: Callable[[], any], onDone: Callable[[], any] | None
) -> JsxElement;
