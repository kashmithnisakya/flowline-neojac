"""The Workspace page's Roles section: Flowline's four roles and the steps each one owns, read only."""

glob:pub ROLES_NOTE: str = "Flowline gives every workspace these roles. They cannot be added, "
    "renamed or deleted.";

def:pub RolesSection(
    roles: list[RoleView] = [], steps: list[StepView] = [], loading: bool = False
) -> JsxElement;
