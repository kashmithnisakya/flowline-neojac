"""The inline form that adds a role or renames one: its name and what it does."""

import from "react" { useEffect }

def:pub RoleForm(
    name: str,
    blurb: str,
    submitLabel: str,
    saving: bool,
    onName: Callable[[str], any],
    onBlurb: Callable[[str], any],
    onSubmit: Callable[[], any],
    onCancel: Callable[[], any],
    problem: str = "",
) -> JsxElement;
