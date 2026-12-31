"""The Agents page's Settings tab: the coding agent, the keys, the daily limit, what is
sent, and Ready for agents."""

def:pub AgentSettings(
    keys: AiKeys | None,
    runner: str,
    agents: list[AgentView],
    started: bool,
    items: list[ReadyItem],
    openKey: str,
    onChanged: Callable[[], any],
    onChoose: Callable[[], any],
    onAct: Callable[[str], any],
) -> JsxElement;
