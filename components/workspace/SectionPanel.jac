"""One section of the Settings window: its header, then one white group of rows."""

glob:pub FLUSH: str = "overflow-hidden [&_.surface]:rounded-none [&_.surface]:border-0 "
    "[&_.surface]:bg-transparent";

def:pub SectionPanel(
    section: str,
    title: str,
    help: str = "",
    count: str = "",
    actions: any = None,
    flush: bool = False,
    apart: bool = False,
    children: any = None,
) -> JsxElement;
