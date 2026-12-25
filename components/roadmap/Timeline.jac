"""The roadmap grid: the week row, then one group per step in the board's order."""

import from "react" { useEffect, useLayoutEffect }

def:pub RoadmapTimeline(
    fromDate: str,
    weeks: int,
    today: str,
    groups: list[dict[str, any]],
    onOpen: Callable[[str], any],
    placeholder: int = 0,
) -> JsxElement;
