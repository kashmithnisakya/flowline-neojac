"""The custom provider's extra fields: an OpenAI-compatible https address and the model name to call there."""

def:pub CustomFields(
    baseUrl: str, model: str, onBase: Callable[[str], any], onModel: Callable[[str], any]
) -> JsxElement;
