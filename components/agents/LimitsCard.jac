"""The default model for new agents and the daily token budget every agent run counts against."""

def:pub LimitsCard(
    models: list[list[str]],
    defaultModel: str,
    dailyTokens: int,
    tokensToday: int,
    busy: bool,
    onSave: Callable[[str, int], any],
) -> JsxElement;
