"""The new-task dialog's row of chips: project, step, due date, priority, and More."""

glob CHIP: str = "h-7! w-auto gap-1.5 rounded-md border border-border bg-transparent px-2 text-ui "
         "font-normal shadow-none hover:bg-bg-hover",
     ADD: str = "inline-flex h-7 items-center gap-1.5 rounded-md border border-border px-2 text-ui "
         "text-text-secondary hover:bg-bg-hover hover:text-text-primary",
     MORE: str = "inline-flex h-7 items-center rounded-md px-2 text-ui text-text-secondary "
         "hover:bg-bg-hover hover:text-text-primary";

def:pub NewTaskChips(
    form: dict[str, str],
    projects: list[Project],
    columnKeys: list[str],
    columnLabels: list[str],
    colors: list[str],
    moreOpen: bool,
    onField: Callable[[str, str], any],
    onMore: Callable[[], any],
) -> JsxElement;
