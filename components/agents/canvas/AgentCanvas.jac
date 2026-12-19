"""An agent's canvas: a scrolling dot grid with its six setting nodes over the dashed arrows that join them."""

def:pub AgentCanvas(
    agent: AgentView,
    draft: dict[str, any],
    nodes: list[dict[str, any]],
    steps: list[StepView],
    repos: list[RepoView],
    sel: str,
    onSelect: Callable[[str], any],
    onMove: Callable[[str, float, float], any],
    onDropped: Callable[[], any],
) -> JsxElement;
