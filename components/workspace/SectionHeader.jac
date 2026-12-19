"""A workspace section's header: its title and count, one line of help, and the section's tools."""

def:pub SectionHeader(
    id: str, title: str, help: str = "", count: str = "", actions: any = None
) -> JsxElement;
