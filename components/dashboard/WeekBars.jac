"""The plot of Done per week: one thin bar per week on one baseline, this week lighter because it is not over."""

glob DONE_COLOR: str = "var(--series-done)";

def:pub WeekBars(labels: list[str], finished: list[int], added: list[int]) -> JsxElement;
