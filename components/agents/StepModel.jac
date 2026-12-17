"""The last step of the agent dialog: the model, from the keys the workspace has saved."""

def:pub StepModel(
    draft: dict[str, any],
    models: list[list[str]],
    onField: Callable[[str, any], any],
    onGoKeys: Callable[[], any],
) -> JsxElement;
