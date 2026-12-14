"""The header every project page shares: the project's name, its three views as tabs, and the page's actions."""

import from "@jac/runtime" { Link }

glob VIEWS: list[dict[str, str]] = [
    {"key": "board", "label": "Board", "to": "/board"},
    {"key": "flowline", "label": "Flow line", "to": "/flowlines"},
    {"key": "roadmap", "label": "Roadmap", "to": "/roadmap"},
];

def:pub ProjectHead(
    projects: list[Project], project: str, view: str, actions: any = None, children: any = None
) -> JsxElement;
