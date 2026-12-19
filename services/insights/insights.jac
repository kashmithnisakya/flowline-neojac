"""Exact workspace figures with no model: what the Overview shows beside its counts."""

glob STALE_AFTER_DAYS: int = 7;

obj BlockedItem {
    has task_id: str,
        title: str,
        project: str,
        reason: str,
        since: str;
}

obj ReviewItem {
    has task_id: str,
        title: str,
        project: str,
        review_due: str,
        pr_link: str,
        waiting_days: int;
}

obj AgingItem {
    has task_id: str,
        title: str,
        project: str,
        status: str,
        idle_days: int;
}

def _days_between(earlier: str, later: str) -> int;
def _ordinal(iso: str) -> int;

def _today -> str;
def _reasons_between(
    holder: Root, open: list[Task], since: str, until: str
) -> dict[str, tuple[str, str]];
def _blocked_items(
    open: list[Task], names: TaskNames, reasons: dict[str, tuple[str, str]]
) -> list[BlockedItem];
def _review_items(open: list[Task], names: TaskNames, today: str) -> list[ReviewItem];
def _aging_items(open: list[Task], names: TaskNames, today: str) -> list[AgingItem];

obj OverviewData {
    has counts: TaskTotals,
        logs: LogTotals,
        attention: list[TaskRow],
        attention_total: int,
        projects: list[Project],
        review_queue: list[ReviewItem],
        aging: list[AgingItem],
        blocked: list[BlockedItem];
}

walker:prot OverviewSnapshot {
    has monday: str = "",
        from_date: str = "",
        attention_size: int = 8,
        reports: list[OverviewData] = [];

    can build with Root entry;
}
