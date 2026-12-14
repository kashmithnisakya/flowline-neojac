"""The question asked once before an agent and its canvas are deleted."""

def:pub DeleteAgentDialog(
    agent: AgentView | None, busy: bool, onConfirm: Callable[[], any], onCancel: Callable[[], any]
) -> JsxElement;
