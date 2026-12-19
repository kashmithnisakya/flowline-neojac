"""The setup preview's board: the project's name, the people added as avatars and the chosen steps, stacked."""

glob SHOWN: int = 6,
     WAITING: list[str] = ["w-3/5", "w-2/5", "w-1/2"];

def:pub PreviewBoard(
    project: str, people: list[str], steps: list[dict[str, any]], waiting: bool = False
) -> JsxElement;
