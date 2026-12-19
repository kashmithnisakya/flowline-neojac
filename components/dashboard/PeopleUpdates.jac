"""Each person's task updates this week as a Monday to Sunday strip, in the Overview's History."""

def dayFill(count: int) -> str;

def stripLabel(byDay: list[int], dayNames: list[str], todayIndex: int) -> str;

def DayStrip(byDay: list[int], dayNames: list[str], todayIndex: int) -> JsxElement;

def DayInitials(dayNames: list[str], todayIndex: int) -> JsxElement;

def:pub PeopleUpdates(
    rows: list[dict[str, any]],
    dayNames: list[str],
    todayIndex: int,
    placeholder: bool = False,
    placeholderRows: int = 5,
) -> JsxElement;
