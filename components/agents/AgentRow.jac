"""One role's agent as a row: the role, the steps it wakes on, the agent, its model, today's runs and its switch."""

glob NO_HOST: str = "This server is not set up to run agents.",
     AGENT_COLS: str = "md:grid-cols-[minmax(0,1.4fr)_minmax(0,1.2fr)_minmax(0,1fr)_minmax(0,0.6fr)_minmax(0,0.8fr)_3rem]";

def:pub AgentRow(
    agent: AgentView,
    steps: list[StepView],
    sandbox: bool,
    picked: bool,
    busy: bool,
    onPick: Callable[[], any],
    onToggle: Callable[[bool], any],
) -> JsxElement;
