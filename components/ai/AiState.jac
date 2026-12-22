"""The bar over the Agents page: that the agents run, on what model and key, or the one reason that nothing runs."""

def:pub AiState(
    state: str,
    words: AgentsWords,
    maker: str,
    model: str,
    keyLast: str,
    loading: bool,
    onAct: Callable[[], any],
) -> JsxElement;
