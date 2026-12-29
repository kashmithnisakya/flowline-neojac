"""The coding agents as rows to pick one from: its name, its maker, and whether that
maker's key is saved."""

def:pub RunnerRows(
    picked: str, keys: AiKeys | None, onPick: Callable[[str], any]
) -> JsxElement;
