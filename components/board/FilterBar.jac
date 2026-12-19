"""The board's toolbar: the Filter popover with its active chips, saved sets, the title filter, Display and the count."""

glob PRIORITY_ROWS: list[list[str]] = [["High", "High"], ["Medium", "Medium"], ["Low", "Low"]],
     ESTIMATE_ROWS: list[list[str]] = [["yes", "Estimated"], ["no", "Unestimated"]];

def countText(openCount: int, doneCount: int, hiddenCount: int) -> str;

def:pub FilterBar(
    members: list[MemberView],
    project: str,
    assignee: str,
    category: str,
    hideDone: bool,
    onAssignee: Callable[[str], any],
    onCategory: Callable[[str], any],
    onHideDone: Callable[[], any],
    categories: list[str] = [],
    spareCategories: list[str] = [],
    tags: list[str] = [],
    tag: str = "All",
    estimate: str = "All",
    onTag: Callable[[str], any] = None,
    onEstimate: Callable[[str], any] = None,
    priority: str = "All",
    onPriority: Callable[[str], any] = None,
    due: str = "All",
    onDue: Callable[[str], any] = None,
    tally: Callable[[str, list[str]], list[int]] = None,
    query: str = "",
    onQuery: Callable[[str], any] = None,
    onClear: Callable[[], any] = None,
    openCount: int = 0,
    doneCount: int = 0,
    doneAll: bool = False,
    hiddenCount: int = 0,
    doneDays: int = 7,
    hideEmpty: bool = False,
    onHideEmpty: Callable[[], any] = None,
    onExpandAll: Callable[[], any] = None,
    onCollapseAll: Callable[[], any] = None,
    sets: any = None,
) -> JsxElement;
