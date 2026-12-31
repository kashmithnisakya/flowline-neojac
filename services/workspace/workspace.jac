"""The workspace read: projects, flow line, repos, roles and filter sets in one call.
Also the organization."""

glob ORG_NAME_MAX: int = 120,
     GUIDE_NOTES: list[str] = ["line", "hide", "show"];

obj GuideView {
    has hidden: bool = False,
        line_seen: bool = False,
        named: bool = False,
        tests_step: str = "",
        tests_agent: str = "",
        tests_set: bool = False,
        ran: bool = False;
}

obj WorkspaceView {
    has projects: list[Project],
        steps: list[StepView],
        repos: list[RepoView],
        roles: list[RoleView],
        filter_sets: list[FilterSetView],
        github_connected: bool,
        flow_name: str,
        template_key: str,
        github: GithubConnectionView,
        webhook_live: bool,
        guide: GuideView,
        ai_open: int = 0,
        chat_needs_key: bool = False;
}

def workspace_view(holder: Root) -> WorkspaceView;
def guide_view(holder: Root, steps: list[StepView]) -> GuideView;
def read_workspace(holder: Root) -> WorkspaceView;

walker:prot GetWorkspace {
    has reports: list[WorkspaceView] = [];

    can gather with Root entry;
}

def organization_of(holder: Root) -> Organization | None;

walker:prot GetOrganization {
    has reports: list[OrganizationView] = [];

    can read with Root entry;
}

walker:prot SaveOrganization {
    has name: str = "",
        reports: list[OrganizationView] = [];

    can keep with Root entry;
}

walker:prot NoteGuide {
    has item: str = "",
        reports: list[GuideView] = [];

    can note with Root entry;
}
