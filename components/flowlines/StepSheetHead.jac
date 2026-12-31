"""A step sheet's header: the status icon, the step's name, where it sits, Open on Board
and a close button."""

import from "@jac/runtime" { Link }

def:pub StepSheetHead(
    step: StepView,
    place: str = "",
    closable: bool = True,
    onClose: Callable[[], any] = None,
) -> JsxElement;
