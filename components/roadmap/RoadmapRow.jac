"""One task on the roadmap: its title in the sticky column, its bar across the weeks with the title on it."""

def:pub RoadmapRow(
    t: TaskRow,
    first: str,
    last: str,
    blocked: bool,
    win: dict[str, any],
    onOpen: Callable[[str], any],
) -> JsxElement;
