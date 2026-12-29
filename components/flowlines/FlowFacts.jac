"""The flow line's name and one line of what it holds, in the key under the drawing."""

def plural(n: int, noun: str) -> str;
def rolesText(owning: int, total: int) -> str;
def:pub FlowFacts(
    lineName: str,
    steps: int = 0,
    transitions: int = 0,
    roles: int = 0,
    roleTotal: int = 0,
) -> JsxElement;
