"""One task on the phone roadmap: its whole title, when it ends, its step and its days
in the week."""

def:pub AgendaRow(
    it: dict[str, any], today: str, onOpen: Callable[[str], any]
) -> JsxElement;
