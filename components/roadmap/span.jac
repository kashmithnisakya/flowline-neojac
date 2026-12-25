"""Day arithmetic for the roadmap's window: days read as UTC, positions as percentages of the window."""

glob DAY_MS: int = 86400000;

def:pub dayNumber(iso: str) -> int;

def:pub isoOfDay(n: int) -> str;

def:pub shiftIso(iso: str, days: int) -> str;
def:pub mondayOf(iso: str) -> str;

def:pub weeksIn(first: str, last: str) -> int;
def:pub ticksOf(origin: int, weeks: int) -> list[dict[str, int]];

def:pub pct(days: int, total: int) -> str;
def:pub spanStyle(first: str, last: str, origin: int, total: int) -> dict[str, str];
