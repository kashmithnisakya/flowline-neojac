"""An agent's repository and the commands it may run, as the edit sheet and the canvas's Allowed node both edit them."""

def:pub AllowedFields(
    draft: dict[str, any], repos: list[RepoView], onField: Callable[[str, any], any]
) -> JsxElement;
