"""One project's row on the Overview: its name, one stacked bar and done of total, and the bar's legend."""

glob PARTS: list[list[str]] = [
    ["done", "var(--series-done)", "Done"],
    ["open", "var(--series-open)", "Open"],
    ["alarm", "var(--series-blocked)", "Overdue or blocked"],
];

def share(part: int, whole: int) -> str;

def:pub ProjectRow(row: dict[str, any]) -> JsxElement;

def:pub ProjectLegend -> JsxElement;
