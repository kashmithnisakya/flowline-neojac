"""The ACP agent node's setting: which coding agent runs, fixed for now, and the model it runs on."""

def:pub InspectAgent(runner: str, model: str, onModel: Callable[[str], any]) -> JsxElement;
