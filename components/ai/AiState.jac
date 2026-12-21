"""The bar over the Agents page: that the agents run and on what key, or the one reason that nothing runs."""

def:pub AiState(
    state: str,
    words: AgentsWords,
    maker: str,
    keyLast: str,
    loading: bool,
    onKey: Callable[[], any],
) -> JsxElement;
