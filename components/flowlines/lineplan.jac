"""The flow line as one line: stations in the board's order, side steps hung below,
every other arrow an arc."""

glob:pub MARK_HALF: float = 24.0,
         LABEL_H: float = 20.0;
glob GLYPH_R: float = 13.0,
     DIAMOND_R: float = 17.0,
     TEXT_GAP: float = 24.0,
     LABEL_PAD: float = 12.0,
     LABEL_LIFT: float = 4.0,
     MIN_PITCH: float = 112.0,
     ARC_RISE: float = 64.0,
     ARC_STEP: float = 34.0,
     SIDE_DROP: float = 52.0,
     HOOK_X: float = 14.0,
     ARROW_LEN: float = 7.0,
     SPREAD_MAX: float = 1.4;
def:pub sideHosts(steps: list[StepView], order: list[str]) -> dict[str, str];
def reachX(kind: str) -> float;
def bez(p: list[float], t: float) -> list[float];
def arrowHead(tx: float, ty: float, fx: float, fy: float) -> dict[str, any];
def cubicPath(p: list[float]) -> dict[str, any];
def hookAt(p: list[float], leftmost: bool) -> list[float];
def pendants(
    sides: list[str],
    unitW: dict[str, float],
    foot: float,
    labelW: dict[str, float],
    host: str,
) -> dict[str, any];
def:pub linePlan(
    steps: list[StepView],
    order: list[str],
    unitW: dict[str, float],
    unitH: dict[str, float],
    labelW: dict[str, float],
    room: float = 0.0,
) -> dict[str, any];
