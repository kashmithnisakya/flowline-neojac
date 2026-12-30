"""What is asked when a coding agent is chosen: which one, its key, its model, and
whether all roles use it or one."""

def:pub ChooseForm(
    runner: str,
    model: str,
    role: str,
    total: int,
    keys: AiKeys | None,
    busy: bool,
    refused: str,
    onUse: Callable[[dict[str, any]], any],
    onKey: Callable[[str], any],
    onCancel: Callable[[], any],
) -> JsxElement;
