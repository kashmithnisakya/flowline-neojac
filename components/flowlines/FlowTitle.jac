"""The flow line's name and one line of what it holds, an input while it is being renamed."""

def plural(n: int, noun: str) -> str;
def rolesText(owning: int, total: int) -> str;

def:pub FlowTitle(
    lineName: str,
    steps: int = 0,
    transitions: int = 0,
    roles: int = 0,
    roleTotal: int = 0,
    renaming: bool = False,
    nameDraft: str = "",
    pending: bool = False,
    onDraft: Callable[[str], any] = None,
    onRename: Callable[[], any] = None,
) -> JsxElement;
