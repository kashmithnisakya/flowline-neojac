"""The header every project page shares: the project's name, its views, the page's tools
and actions, the pinned step line."""

import from "@jac/runtime" { Link }

glob VIEWS: list[dict[str, str]] = [
    {"key": "board", "label": "Board", "to": "/board"},
    {"key": "flowline", "label": "Flow line", "to": "/flowlines"},
    {"key": "roadmap", "label": "Roadmap", "to": "/roadmap"},
    {"key": "settings", "label": "Settings", "to": "/project"},
];

glob TRACK: str = "flex h-8 shrink-0 gap-0.5 rounded-lg bg-bg-surface p-0.5 "
         "max-lg:h-11 max-lg:max-w-md max-lg:flex-1 max-lg:rounded-xl max-lg:p-1",
     TAB: str = "inline-flex h-7 items-center rounded-md px-3 text-ui "
         "whitespace-nowrap transition-colors max-lg:relative max-lg:h-9 max-lg:flex-1 "
         "max-lg:justify-center max-lg:px-1 max-lg:before:absolute "
         "max-lg:before:inset-x-0 max-lg:before:-inset-y-1 ",
     TAB_ON: str = "bg-card font-medium text-text-primary ring-1 ring-border",
     TAB_OFF: str = "text-text-secondary hover:text-text-primary";

def:pub ProjectHead(
    projects: list[Project],
    project: str,
    view: str,
    actions: any = None,
    lined: bool = False,
    children: any = None,
    tools: any = None,
) -> JsxElement;
