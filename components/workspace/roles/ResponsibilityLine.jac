"""One AI responsibility under its role: its switch, what it does and where, and a note while AI is off."""

def:pub ResponsibilityLine(
    label: str,
    detail: str,
    enabled: bool,
    paused: bool,
    switchLabel: str,
    onToggle: Callable[[bool], any],
    onOpen: Callable[[], any],
    onOrganization: Callable[[], any],
) -> JsxElement;
