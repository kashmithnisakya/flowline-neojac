"""The new-task dialog's rarer fields, behind More: start date, estimate, category and tags."""

def:pub NewTaskMore(
    form: dict[str, str], categories: list[str], onField: Callable[[str, str], any]
) -> JsxElement;
