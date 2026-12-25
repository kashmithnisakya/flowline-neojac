"""The key under the flow line drawing: what the line holds, the kinds in use, how to read the wires and a pan hint."""

def Wire(soft: bool = False) -> JsxElement;
def:pub FlowKey(
    usedKinds: list[str],
    showBack: bool = False,
    issues: list[str] = [],
    facts: JsxElement = None,
    factsOnly: bool = False,
) -> JsxElement;
