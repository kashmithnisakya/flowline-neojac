"""Saved board filters in the browser: their stored form, a summary of a set, and the project a page opens on."""

glob DUE_SAID: dict[str, str] = {
    "overdue": "Overdue",
    "week": "Due this week",
    "none": "No due date",
};

def:pub filterValue(filters: dict[str, str], key: str) -> str;
def:pub trimFilters(picked: dict[str, str]) -> dict[str, str];
def:pub defaultProject(projects: list[Project]) -> str;
def:pub filterKey(filters: dict[str, str]) -> str;
def:pub filterSummary(filters: dict[str, str], members: list[MemberView]) -> str;
def:pub readBoardFilters -> dict[str, any];
def:pub keepBoardFilters(filters: dict[str, str], setId: str, name: str);
