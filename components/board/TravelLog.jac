"""Travel: one task's log entries, newest first, each a dot, a sentence and when it happened in words."""

glob DAY_SHORT: list[str] = ["Sun", "Mon", "Tue", "Wed", "Thu", "Fri", "Sat"],
     FALLBACK_DAYS: int = 180;

def clockOf(d: any) -> str;
def stampOf(row: LogEntry, today: str) -> str;
def exactOf(row: LogEntry) -> str;

def byStamp(row: LogEntry) -> str;

def:pub TravelLog(taskId: str, since: str = "", refreshKey: str = "") -> JsxElement;
