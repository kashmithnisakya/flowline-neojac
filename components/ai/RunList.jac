"""The AI page's activity: every run in the workspace, newest first and paged, or only those that need a look."""

glob TAB: str = "h-[26px] max-lg:min-w-11 rounded-[5px] px-2.5 text-[12.5px] ";

def:pub RunList(
    rows: list[AgentRunLine],
    attention: bool,
    hasMore: bool,
    loading: bool,
    calm: bool,
    busy: bool,
    aiEnabled: bool,
    onFilter: Callable[[bool], any],
    onMore: Callable[[], any],
    onRetry: Callable[[str], any],
    onCancel: Callable[[str], any],
) -> JsxElement;
