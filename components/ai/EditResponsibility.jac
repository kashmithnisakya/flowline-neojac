"""The editor for one responsibility a role holds: its form, the save and the removal."""

import from "sonner" { toast }

def formOf(r: ResponsibilityView | None) -> dict[str, str];

def:pub EditResponsibility(
    open: bool,
    roleName: str,
    item: ResponsibilityView | None,
    steps: list[StepView],
    onOpenChange: Callable[[bool], any],
    onChanged: Callable[[], any],
    onClosed: Callable[[Event], any],
) -> JsxElement;
