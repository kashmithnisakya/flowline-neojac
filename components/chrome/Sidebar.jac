"""The left sidebar at lg and up: the workspace, search, Overview, AI, the projects, Workspace and the account."""

import from "@jac/runtime" { Link }

glob WORKSPACE: dict[str, str] = {"key": "workspace", "label": "Workspace", "to": "/workspace"},
     OVERVIEW: dict[str, str] = {"key": "overview", "label": "Overview", "to": "/overview"};

def:pub Sidebar(
    path: str,
    orgName: str,
    account: str,
    themeChoice: str,
    mod: str,
    onSearch: Callable[[], any],
    onTheme: Callable[[str], any],
    onSignOut: Callable[[], any],
) -> JsxElement;
