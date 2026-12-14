"""The People menu that picks a task's assignees, shared by the task sheet and the new-task dialog."""

def Pick(m: MemberView, on: bool, onToggle: Callable[[str], any]) -> JsxElement;

def:pub PeoplePicker(
    members: list[MemberView],
    project: str,
    assignees: list[str],
    onToggle: Callable[[str], any],
    triggerClass: str,
    children: any = None,
) -> JsxElement;
