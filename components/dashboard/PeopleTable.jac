"""People on the Overview, one row each: their open work and what is overdue."""

def:pub PeopleTable(
    rows: list[dict[str, any]], placeholder: bool = False, placeholderRows: int = 5
) -> JsxElement;
