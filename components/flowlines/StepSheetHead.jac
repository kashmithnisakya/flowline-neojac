"""A step sheet's header: the status icon, the step's name, where it sits on the line and a close button."""

def:pub StepSheetHead(
    step: StepView, place: str = "", closable: bool = True, onClose: Callable[[], any] = None
) -> JsxElement;
