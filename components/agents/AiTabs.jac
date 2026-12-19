"""The Agents page's tabs: the agents, the Anthropic key, and the runs."""

glob AI_TABS: list[list[str]] = [["agents", "Agents"], ["key", "Key"], ["runs", "Runs"]];

def:pub AiTabs(tab: str, onTab: Callable[[str], any]) -> JsxElement;
