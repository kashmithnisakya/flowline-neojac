"""The Overview's burn-up chart: scope and done as running totals per week, with a tooltip for each week."""

glob SCOPE_COLOR: str = "var(--series-active)",
     DONE_COLOR: str = "var(--series-done)";

def:pub BurnUpChart(labels: list[str], scope: list[int], done: list[int]) -> JsxElement;
