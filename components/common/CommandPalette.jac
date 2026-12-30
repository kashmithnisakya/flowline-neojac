"""The command palette: jump to a page, run an action, reopen a recent task or find one
by title."""

import from "@jac/runtime" { navigate, useLocation }
import from "react" { useEffect }

glob:pub NAV_PAGES: list[dict[str, str]] = [
    {
        "key": "overview",
        "label": "Overview",
        "to": "/overview",
        "group": "home",
        "keywords": "insights charts progress blocked overdue report",
    },
    {
        "key": "ai",
        "label": "Agents",
        "to": "/ai",
        "group": "home",
        "keywords": "agents runs coding model keys",
    },
    {
        "key": "ai-settings",
        "label": "Agents settings",
        "to": "/ai?tab=settings",
        "group": "home",
        "keywords": "claude codex anthropic openai key token limit what is sent pause "
            "ready",
    },
    {
        "key": "board",
        "label": "Board",
        "to": "/board",
        "group": "project",
        "keywords": "tasks steps cards list",
    },
    {
        "key": "flowline",
        "label": "Flow line",
        "to": "/flowlines",
        "group": "project",
        "keywords": "workflow steps process transitions design",
    },
    {
        "key": "roadmap",
        "label": "Roadmap",
        "to": "/roadmap",
        "group": "project",
        "keywords": "timeline schedule plan dates",
    },
    {
        "key": "project-settings",
        "label": "Project settings",
        "to": "/project",
        "group": "project",
        "keywords": "repositories github switches import runs on its own rename archive",
    },
    {
        "key": "settings",
        "label": "Settings",
        "to": "settings:",
        "group": "settings",
        "keywords": "preferences workspace organization configure",
    },
];

glob ACTIONS: list[dict[str, str]] = [
         {"key": "new-task", "label": "New task", "keywords": "create add card"},
         {
             "key": "new-project",
             "label": "New project",
             "keywords": "create add project repository",
         },
         {
             "key": "chat",
             "label": "Open chat",
             "keywords": "ask agent assistant question standup help",
         },
         {
             "key": "keys",
             "label": "Keyboard shortcuts",
             "keywords": "keys hotkeys help",
         },
         {
             "key": "theme",
             "label": "Switch theme",
             "keywords": "dark light mode appearance",
         },
         {"key": "signout", "label": "Sign out", "keywords": "log out logout"},
     ],
     RECENT_KEY: str = "flowline-recent-tasks",
     CHAT_PICKED: int = -2,
     MAX_TASKS: int = 8,
     MAX_RECENT: int = 5;
def matches(label: str, keywords: str, q: str) -> bool;
def readRecent -> list[dict[str, str]];

def rememberTask(id: str, title: str, project: str);
def:pub PageIcon(name: str, size: int = 16, className: str = "") -> JsxElement;

def:pub CommandPalette(
    open: bool, onOpenChange: Callable[[bool], any], canChat: bool = True
) -> JsxElement;
