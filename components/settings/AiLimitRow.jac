"""The Agents page's daily token limit: saved when the field loses focus, with a check
once it is kept."""

import from "sonner" { toast }

def:pub AiLimitRow(
    dailyTokens: int, tokensToday: int, defaultModel: str, onSaved: Callable[[], any]
) -> JsxElement;
