"""The Workspace page's Roles section: who holds each role, which steps it owns and what AI it has."""

import from "sonner" { toast }

def:pub RolesSection(
    members: list[MemberView] = [],
    roles: list[RoleView] = [],
    steps: list[StepView] = [],
    loading: bool = False,
    onChanged: Callable[[], any] = None,
    onPeople: Callable[[], any] = None,
    responsibilities: list[ResponsibilityView] = [],
) -> JsxElement;
