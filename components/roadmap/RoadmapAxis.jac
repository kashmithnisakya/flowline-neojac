"""The week row above the roadmap, with today named once, and the week lines behind its rows."""

def:pub RoadmapAxis(fromDate: str, weeks: int, today: str) -> JsxElement;

def todayLeft(days: int, total: int) -> str;
def:pub WeekLines(origin: int, weeks: int) -> JsxElement;
