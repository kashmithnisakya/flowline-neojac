"""One role in the AI page's table: its name, the steps it owns, and a switch per responsibility."""

import from "sonner" { toast }

glob FIRST: str = "flex min-h-5 items-center max-lg:min-h-[27px]";

def:pub respName(key: str) -> str;

def:pub respWords(r: ResponsibilityView, steps: list[StepView]) -> str;

async def turn(roleId: str, kept: ResponsibilityView | None, key: str, wanted: bool) -> bool;

def:pub RoleLine(
    role: RoleView,
    owned: list[StepView],
    held: list[ResponsibilityView],
    onEdit: Callable[[str], any],
    onChanged: Callable[[], any],
) -> JsxElement;
