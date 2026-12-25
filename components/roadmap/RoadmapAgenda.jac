"""The roadmap under 640 px: the weeks down the page, each task listed once, in the week it ends."""

import from "react" { useEffect }

def:pub RoadmapAgenda(
    fromDate: str,
    weeks: int,
    today: str,
    groups: list[dict[str, any]],
    onOpen: Callable[[str], any],
    placeholder: int = 0,
) -> JsxElement;
