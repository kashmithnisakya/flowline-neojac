"""This week by day in the Overview's History: moves to Done per day, or a note when there is nothing to count."""

def:pub ThisWeek(
    days: list[dict[str, any]],
    chartState: str = "chart",
    chartNote: str = "",
    note: str = "",
    placeholder: bool = False,
) -> JsxElement;
