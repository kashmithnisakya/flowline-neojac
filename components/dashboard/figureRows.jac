"""The Overview's four figures as rows: each value, how it moved on last week and its last eight weeks."""

glob:pub SPARK_WEEKS: int = 8;

glob FIRST_WEEK: str = "first week of history";

def:pub changeNote(now: int, before: int) -> str;

def:pub lastWeeks(series: list[int], now: int) -> list[int];

def:pub weeksLabel(what: str, weeks: list[int]) -> str;

def:pub daysLate(rows: list[TaskRow], today: str) -> int;

def:pub plainFigure(label: str, value: str, waiting: bool) -> dict[str, any];

def:pub withTrend(
    row: dict[str, any], now: int, series: list[int], what: str, weekly: bool
) -> dict[str, any];

def:pub lateFigure(overdue: int, late: int, dueState: str) -> dict[str, any];

def:pub figureRows(
    done: int,
    added: int,
    addedFailed: bool,
    openNow: int,
    history: any,
    loading: bool,
    late: dict[str, any],
) -> list[dict[str, any]];
