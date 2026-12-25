"""This week's moves to Done as seven bars on one baseline: a stub for none, an outline for days ahead and today."""

glob DONE_COLOR: str = "var(--series-done)";

def:pub DayChart(days: list[dict[str, any]]) -> JsxElement;
