"""The Workspace page's rail: one link per section, and the page shows the chosen one."""

import from "react" { useEffect }

def:pub WorkspaceRail(
    items: list[list[str]], current: str, onSelect: Callable[[str], any]
) -> JsxElement;
