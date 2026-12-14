"""A toggle chip with a tick when picked, for every choice in the agent dialog and the canvas inspector."""

def:pub PickChip(
    label: str, on: bool, onClick: Callable[[], any], hint: str = "", disabled: bool = False
) -> JsxElement;
