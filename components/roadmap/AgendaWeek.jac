"""One part of the phone roadmap: Past due, a week or Later as a header line, then the
tasks that end there."""

def:pub AgendaWeek(
    part: dict[str, any], today: str, onOpen: Callable[[str], any]
) -> JsxElement;
