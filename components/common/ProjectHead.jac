"""The header every project page shares: the project's name, its views as tabs, its actions and the pinned step line."""

import from "@jac/runtime" { Link }

glob VIEWS: list[dict[str, str]] = [
    {"key": "board", "label": "Board", "to": "/board"},
    {"key": "flowline", "label": "Flow line", "to": "/flowlines"},
    {"key": "roadmap", "label": "Roadmap", "to": "/roadmap"},
];

glob TRACK: str = "flex gap-0.5 max-lg:h-11 max-lg:max-w-md max-lg:flex-1 max-lg:rounded-xl "
         "max-lg:bg-bg-surface max-lg:p-1",
     TAB: str = "inline-flex h-[30px] items-center rounded-md px-2.5 text-[13px] transition-colors "
         "max-lg:relative max-lg:h-9 max-lg:flex-1 max-lg:justify-center max-lg:px-1 "
         "max-lg:whitespace-nowrap max-lg:before:absolute max-lg:before:inset-x-0 "
         "max-lg:before:-inset-y-1 ",
     TAB_ON: str = "bg-bg-selected font-medium text-text-primary max-lg:bg-card max-lg:ring-1 "
         "max-lg:ring-border",
     TAB_OFF: str = "text-text-secondary hover:bg-bg-hover hover:text-text-primary";

def:pub ProjectHead(
    projects: list[Project],
    project: str,
    view: str,
    actions: any = None,
    lined: bool = False,
    children: any = None,
) -> JsxElement;
