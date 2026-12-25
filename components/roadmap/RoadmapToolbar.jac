"""The roadmap's toolbar: which weeks and how many of them, then what is scheduled in them and what has no dates."""

import from "@jac/runtime" { Link }

glob:pub WEEK_CHOICES: list[int] = [4, 8, 12];
glob SIZES: list[dict[str, str]] = [
    {"value": "fit", "label": "Fit", "aria": "Fit to the scheduled work"},
    {"value": "4", "label": "4w", "aria": "4w, 4 weeks"},
    {"value": "8", "label": "8w", "aria": "8w, 8 weeks"},
    {"value": "12", "label": "12w", "aria": "12w, 12 weeks"},
];

def:pub RoadmapToolbar(
    rangeLabel: str,
    size: str,
    onSize: Callable[[str], any],
    onEarlier: Callable[[], any],
    onToday: Callable[[], any],
    onLater: Callable[[], any],
    summary: str = "",
    undated: int = 0,
    busy: bool = False,
) -> JsxElement;
