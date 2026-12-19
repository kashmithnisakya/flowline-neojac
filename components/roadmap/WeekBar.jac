"""A task's days inside one week, as a thin bar over seven cells: the phone roadmap's bar."""

glob TONES: dict[str, str] = {
    "open": "bg-text-tertiary",
    "late": "bg-danger",
    "done": "border border-text-tertiary",
};

def cellsOf(first: str, last: str, week: str) -> list[int];

def:pub WeekBar(first: str, last: str, week: str, tone: str) -> JsxElement;
