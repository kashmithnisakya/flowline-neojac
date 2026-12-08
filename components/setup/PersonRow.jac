def:pub PersonRow(
    member: MemberView,
    editing: bool,
    busy: bool,
    onEdit: Callable[[MemberView], any],
    onRemove: Callable[[str], any],
) -> JsxElement;
