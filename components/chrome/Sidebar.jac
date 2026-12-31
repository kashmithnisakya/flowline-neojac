"""The left sidebar at lg and up: the workspace menu, search, Overview, Agents, the
projects, Getting started and Settings."""

glob OVERVIEW: dict[str, str] = {
    "key": "overview",
    "label": "Overview",
    "to": "/overview",
};

def:pub Sidebar(
    path: str,
    orgName: str,
    account: str,
    themeChoice: str,
    mod: str,
    settingsOpen: bool,
    onSearch: Callable[[], any],
    onTheme: Callable[[str], any],
    onSignOut: Callable[[], any],
) -> JsxElement;
