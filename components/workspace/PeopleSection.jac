"""The Workspace page's People section: the roster as a table, with a find box that filters it in the browser."""

def:pub PeopleSection(
    members: list[MemberView],
    projects: list[Project],
    roleOptions: list[str],
    showTags: bool,
    loading: bool,
    handlers: dict[str, any],
    onCreate: Callable[[], any],
) -> JsxElement;
