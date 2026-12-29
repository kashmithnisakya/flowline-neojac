"""The roadmap's one read: every task whose start or due date touches the window,
earliest first."""

glob ROADMAP_MAX_ROWS: int = 400,
     WORKING_DONE_DAYS: int = 7,
     FIT_MIN_DAYS: int = 28,
     FIT_REACH_DAYS: int = 84;

obj RoadmapData {
    has from_date: str,
        to_date: str,
        rows: list[TaskRow],
        starts: list[str],
        ends: list[str],
        unscheduled: int,
        outside: int,
        total: int,
        truncated: bool,
        counts: dict[str, int];
}

def line_counts(holder: Root, working: list[Task]) -> dict[str, int];
def task_span(t: Task) -> list[str];
def dated_spans(tasks: list[Task]) -> list[list[str]];
def fit_window(spans: list[list[str]], today: str) -> tuple[str, str];

walker:prot RoadmapSnapshot {
    has from_date: str = "",
        to_date: str = "",
        project_id: str = "",
        reports: list[RoadmapData] = [];

    can start with Root entry;

    can gather with Project entry;
    def plan(
        holder: Root,
        open: list[Task],
        recent: list[Task],
        only: str,
        counts: dict[str, int],
    ) -> RoadmapData;
}
