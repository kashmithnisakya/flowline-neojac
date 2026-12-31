"""The Agents page's three views, Agents, Activity and Settings, as a segmented control
in its header."""

glob AI_TABS: list[list[str]] = [
    ["agents", "Agents"],
    ["activity", "Activity"],
    ["settings", "Settings"],
];

def:pub AiTabs(tab: str, onTab: Callable[[str], any]) -> JsxElement;
