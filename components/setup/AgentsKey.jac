"""The Agents step's choice: Claude or Codex, the key for its maker or the one saved,
and what a key means."""

def:pub AgentsKey(
    runner: str,
    keys: AiKeys | None,
    busy: bool,
    onRunner: Callable[[str], any],
    onStart: Callable[[str, str], any],
) -> JsxElement;
