"""A titled group of settings rows on a page: a small heading, a line beside it, then
one white surface."""

def:pub SettingsGroup(
    title: str, group: str, detail: str = "", children: any = None
) -> JsxElement;
