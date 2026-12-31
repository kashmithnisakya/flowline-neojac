"""The Overview charts' numbers as a table: per week added, moved to Done, and the
running totals."""

def:pub HistoryTable(
    labels: list[str],
    added: list[int],
    finished: list[int],
    scope: list[int],
    done: list[int],
) -> JsxElement;
