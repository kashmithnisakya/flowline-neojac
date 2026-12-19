"""One starting flow line as a radio card: its name, what it does and its steps, a line of glyphs over their names."""

def:pub TemplateCard(
    template: dict[str, any],
    selected: bool,
    onPick: Callable[[], any],
    onKey: Callable[[KeyboardEvent], any],
) -> JsxElement;
