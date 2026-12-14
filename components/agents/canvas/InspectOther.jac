"""The settings of a canvas's Condition and Approval nodes: an expression to branch on, or the role that approves."""

def:pub InspectOther(
    kind: str, expr: str, who: str, roles: list[RoleView], onCfg: Callable[[str, str], any]
) -> JsxElement;
