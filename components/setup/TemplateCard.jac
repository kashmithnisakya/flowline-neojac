"""One starting flow line as a radio card: its name, what it does and a small line of its steps' glyphs."""

def:pub TemplateCard(
    template: dict[str, any],
    selected: bool,
    onPick: Callable[[], any],
    onKey: Callable[[KeyboardEvent], any],
) -> JsxElement;
