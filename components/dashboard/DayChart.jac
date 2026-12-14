"""This week's moves to Done as one thin bar per day on one baseline."""

glob DONE_COLOR: str = "var(--series-done)";

def:pub DayChart(days: list[dict[str, any]]) -> JsxElement;
