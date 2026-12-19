"""One role, read only: its name, what it does and the steps that name it as owner."""

glob:pub ROLE_GRID: str = "grid grid-cols-1 items-center gap-x-4 gap-y-1 "
    "md:grid-cols-[minmax(0,18rem)_minmax(0,1fr)]";

def:pub RoleRow(role: RoleView, steps: list[StepView]) -> JsxElement;
