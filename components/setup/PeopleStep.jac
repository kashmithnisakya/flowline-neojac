"""Setup step 2, who works on the first project: the people added so far over the form that adds one."""

def:pub PeopleStep(
    project: str,
    added: list[MemberView],
    first: str,
    last: str,
    role: str,
    firstError: str,
    saveError: str,
    busy: bool,
    editingId: str,
    onField: Callable[[str, str], any],
    onSubmit: Callable[[any], any],
    onBack: Callable[[], any],
    onSkip: Callable[[], any],
    onContinue: Callable[[], any],
    onEdit: Callable[[MemberView], any],
    onRemove: Callable[[str], any],
    onCancelEdit: Callable[[], any],
) -> JsxElement;
