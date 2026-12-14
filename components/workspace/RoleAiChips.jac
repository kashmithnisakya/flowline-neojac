"""What AI a role holds, as chips that lead to the AI page, or a dashed Add AI when it has none."""

import from "@jac/runtime" { Link }

def chipName(key: str) -> str;

def:pub RoleAiChips(role: str, items: list[ResponsibilityView]) -> JsxElement;
