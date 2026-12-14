"""The row under the flow line diagram: the kinds in use, how to read the wires, the Roles popover and a pan hint."""

def Wire(dash: str = "") -> JsxElement;

def:pub FlowKey(
    usedKinds: list[str],
    showBack: bool = False,
    issues: list[str] = [],
    roles: list[dict[str, any]] = [],
) -> JsxElement;
