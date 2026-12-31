"""The phone roadmap's arithmetic: the week that lists a task, what a week is called and
how a span reads."""

glob:pub LATE_KEY: str = "late",
         LATER_KEY: str = "later";
glob WEEKDAYS: list[str] = ["Mon", "Tue", "Wed", "Thu", "Fri", "Sat", "Sun"];

def weekday(iso: str) -> str;
def endWord(iso: str, today: str, near: bool) -> str;
def bothEnds(first: str, last: str) -> str;

def:pub weekDates(monday: str) -> str;
def:pub weekTitle(monday: str, today: str) -> str;
def:pub whenOf(first: str, last: str, part: str, week: str, today: str) -> str;

def partOf(
    key: str, rows: list[dict[str, any]], lastDay: str, today: str
) -> dict[str, any];

def:pub partsOf(
    groups: list[dict[str, any]], fromDate: str, weeks: int, today: str
) -> list[dict[str, any]];
