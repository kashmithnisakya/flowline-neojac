impl SettingsPane(
    section: str,
    ask: str,
    account: str,
    onAsked: Callable[[], any],
    onSignOut: Callable[[], any],
) -> JsxElement {
    has projects: list[Project] = [],
        roles: list[RoleView] = [],
        repos: list[RepoView] = [],
        steps: list[StepView] = [],
        loading: bool = True,
        readRound: int = 0;

    async can with entry {
        await loadAll();
    }

    async def loadAll {
        try {
            ws = await loadWorkspace();
            if ws["ok"] {
                projects = ws["projects"];
                roles = ws["roles"];
                repos = ws["repos"];
                steps = ws["steps"];
            } else {
                toast.error("Could not load the workspace");
            }
        } except Exception as e {
            toast.error("Could not load the workspace");
        }
        loading = False;
        readRound = readRound + 1;
    }

    return <div
        data-settings-pane={section}
        className="flex w-full min-w-0 animate-in flex-col gap-6 duration-150 fade-in motion-reduce:animate-none"
    >
        {
            if section == "general" {
                <OrganizationSection key="general" />
            } elif section == "projects" {
                <ProjectsSection
                    key="projects"
                    projects={projects}
                    repos={repos}
                    loading={loading}
                    onChanged={loadAll}
                    askNew={ask == "new"}
                    onAsked={onAsked}
                />
            } elif section == "roles" {
                <RolesSection
                    key="roles"
                    roles={roles}
                    steps={steps}
                    loading={loading}
                />
            } elif section == "ai" {
                <AiSection key="ai" />
            } elif section == "github" {
                <GithubSection key="github" syncKey={readRound} onChanged={loadAll} />
            } elif section == "mcp" {
                <McpSection key="mcp" />
            } elif section == "appearance" {
                <PreferencesSection key="appearance" />
            } else {
                <AccountSection key="account" account={account} onSignOut={onSignOut} />
            }
        }
    </div>;
}
