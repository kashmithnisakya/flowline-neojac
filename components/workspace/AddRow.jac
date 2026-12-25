"""A group's last row in a Settings section: one button that adds a row to the group."""

import from "react" { useEffect }

def:pub AddRow(
    label: str, onAdd: Callable[[], any], pad: str = "px-3", focus: bool = False
) -> JsxElement;
