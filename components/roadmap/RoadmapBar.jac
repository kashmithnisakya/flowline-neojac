"""One task's bar across the roadmap's weeks, with its title: faded with a check when Done, hatched once past due."""

glob HATCH: str = "repeating-linear-gradient(135deg, var(--border-strong) 0 1px, transparent 1px "
         "5px)",
     LATE_HATCH: str = "repeating-linear-gradient(135deg, color-mix(in srgb, var(--danger) 22%, "
         "transparent) 0 4px, transparent 4px 8px)";

def dueAt(first: str, last: str, due: str, win: dict[str, any]) -> str;

def:pub RoadmapBar(
    first: str,
    last: str,
    win: dict[str, any],
    text: str = "",
    due: str = "",
    late: bool = False,
    done: bool = False,
    blocked: bool = False,
) -> JsxElement;
