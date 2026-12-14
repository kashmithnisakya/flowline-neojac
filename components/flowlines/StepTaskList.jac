"""The Tasks section of a step's sheet: its count and scope, then the rows, a loading frame or an empty line."""

def:pub StepTaskList(
    tasks: list[TaskRow],
    count: int,
    loading: bool,
    scope: str,
    today: str,
    hasMore: bool = False,
    loadingMore: bool = False,
    onMore: Callable[[], any] = None,
    onOpenTask: Callable[[str], any] = None,
) -> JsxElement;
