"""One task's bar across the roadmap's weeks: outlined when past due, unfilled when Done, hatched when blocked."""

glob FILL: str = "linear-gradient(var(--bg-selected), var(--bg-selected))",
     HATCH: str = "repeating-linear-gradient(135deg, var(--border-strong) 0 1px, transparent 1px "
         "5px)";

def:pub RoadmapBar(
    first: str,
    last: str,
    win: dict[str, any],
    names: list[str],
    late: bool = False,
    done: bool = False,
    blocked: bool = False,
) -> JsxElement;
