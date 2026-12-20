"""The Agents page's two views, Agents and Activity, as a segmented control in its header."""

glob AI_TABS: list[list[str]] = [["agents", "Agents"], ["activity", "Activity"]];

def:pub AiTabs(tab: str, onTab: Callable[[str], any]) -> JsxElement;
