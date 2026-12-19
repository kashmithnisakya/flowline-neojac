"""The new-task dialog's row of chips: project, step, people, due date, priority, and More."""

glob CHIP: str = "h-[26px]! max-lg:h-7! w-auto gap-1.5 rounded-md border border-border "
         "bg-transparent px-2 text-[12.5px] font-normal shadow-none hover:bg-bg-hover",
     ADD: str = "inline-flex h-[26px] max-lg:h-7 items-center gap-1.5 rounded-md border "
         "border-border px-2 text-[12.5px] text-text-secondary hover:bg-bg-hover "
         "hover:text-text-primary",
     MORE: str = "inline-flex h-[26px] max-lg:h-7 items-center rounded-md px-2 text-[12.5px] "
         "text-text-secondary hover:bg-bg-hover hover:text-text-primary";

def:pub NewTaskChips(
    form: dict[str, str],
    projects: list[Project],
    members: list[MemberView],
    columnKeys: list[str],
    columnLabels: list[str],
    colors: list[str],
    assignees: list[str],
    moreOpen: bool,
    onField: Callable[[str, str], any],
    onToggleAssignee: Callable[[str], any],
    onMore: Callable[[], any],
) -> JsxElement;
