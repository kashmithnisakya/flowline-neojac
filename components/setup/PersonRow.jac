"""One person added in setup: the name opens them in the form for a fix, and the cross archives them."""

def:pub PersonRow(
    member: MemberView,
    editing: bool,
    busy: bool,
    onEdit: Callable[[MemberView], any],
    onRemove: Callable[[str], any],
) -> JsxElement;
