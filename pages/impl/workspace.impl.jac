impl page -> JsxPage {
    has members: list[MemberView] = [],
        projects: list[Project] = [],
        roles: list[RoleView] = [],
        repos: list[RepoView] = [],
        steps: list[StepView] = [],
        loading: bool = True,
        readRound: int = 0,
        current: str = currentFromAddress(),
        askNew: bool = False;

    location = useLocation();

    async can with entry {
        await loadAll();
    }
    useEffect(
        lambda {
            wanted = askedSection(str(location.pathname), str(location.search));
            if wanted {
                current = wanted;
            }
        },
        [location.key],
    );
    useEffect(
        lambda -> any {
            w: any = window;
            blank: dict[str, any] = {};
            onNewProject = lambda (e: any) {
                current = "projects";
                askNew = True;
                w.history.replaceState(blank, "", "/workspace?tab=projects");
            };
            w.addEventListener("flowline:new-project", onNewProject);
            params: any = new(w.URLSearchParams, str(w.location.search));
            if params.get("new") {
                onNewProject(None);
            }
            return lambda { w.removeEventListener("flowline:new-project", onNewProject); };
        },
        [],
    );

    async def loadAll {
        try {
            ws = await loadWorkspace();
            if ws["ok"] {
                members = ws["members"];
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
    def selectSection(value: str) {
        current = value;
        w: any = window;
        w.scrollTo({"top": 0, "left": 0, "behavior": "instant"});
        if str(w.location.pathname) != "/workspace"
            or ("tab=" + value) not in str(w.location.search)
        {
            blank: dict[str, any] = {};
            w.history.replaceState(blank, "", "/workspace?tab=" + value);
        }
    }

    active = [m for m in members if m.active];

    return <div className="w-full">
        <div
            className="flex flex-col gap-4 md:grid md:grid-cols-[160px_minmax(0,1fr)] md:items-start md:gap-6"
        >
            <WorkspaceRail items={SECTIONS} current={current} onSelect={selectSection} />
            <div
                key={current}
                className="flex w-full max-w-[920px] min-w-0 animate-in flex-col gap-6 duration-150 fade-in motion-reduce:animate-none"
            >
                {
                    if current == "organization" {
                        <OrganizationSection key="organization" />
                    }
                }
                {
                    if current == "projects" {
                        <ProjectsSection
                            key="projects"
                            members={active}
                            projects={projects}
                            repos={repos}
                            loading={loading}
                            onChanged={loadAll}
                            askNew={askNew}
                            onAsked={lambda { askNew = False; }}
                        />
                    }
                }
                {
                    if current == "roles" {
                        <RolesSection key="roles" roles={roles} steps={steps} loading={loading} />
                    }
                }
                {
                    if current == "github" {
                        <GithubSection key="github" syncKey={readRound} onChanged={loadAll} />
                    }
                }
                {
                    if current == "mcp" {
                        <McpSection key="mcp" />
                    }
                }
                {
                    if current == "preferences" {
                        <PreferencesSection key="preferences" />
                    }
                }
            </div>
        </div>
    </div>;
}
