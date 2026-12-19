"""A group's last row on the Workspace page: one button that adds a row to the group."""

import from "react" { useEffect }

def:pub AddRow(
    label: str, onAdd: Callable[[], any], pad: str = "px-3", focus: bool = False
) -> JsxElement;
