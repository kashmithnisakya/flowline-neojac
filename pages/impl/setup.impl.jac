impl boardOrder(steps: list[dict[str, any]]) -> list[dict[str, any]] {
    ordered: list[dict[str, any]] = [];
    for s in steps {
        at = 0;
        for o in ordered {
            if float(o.get("x", 0.0)) <= float(s.get("x", 0.0)) {
                at = at + 1;
            }
        }
        ordered = ordered[:at] + [s] + ordered[at:];
    }
    return ordered;
}

impl templateSteps -> list[StepView] {
    found = [t for t in FLOW_LINE_TEMPLATES if t["key"] == SETUP_TEMPLATE];
    if len(found) == 0 {
        return [];
    }
    raw: list[dict[str, any]] = found[0]["steps"];
    links: list[list[int]] = found[0]["links"];
    views: list[StepView] = [];
    for s in boardOrder(raw) {
        name = str(s["name"]);
        owner = str(s["owner"]);
        views.append(
            StepView(
                id=name,
                name=name,
                kind=str(s["kind"]),
                color=str(s["color"]),
                x=float(s["x"]),
                y=float(s["y"]),
                sort_order=0.0,
                owner="Anyone" if owner == "anyone" else owner,
                next_ids=[
                    str(raw[l[1]]["name"])
                    for l in links
                    if str(raw[l[0]]["name"]) == name
                ],
            ),
        );
    }
    return views;
}

impl page -> JsxPage {
    has step: str = askedStep() or "workspace",
        ready: bool = False,
        failed: str = "",
        retrying: bool = False,
        orgName: str = "",
        savedOrg: str = "",
        projectName: str = "",
        projectId: str = "",
        savedProject: str = "",
        orgError: str = "",
        projectError: str = "",
        saveError: str = "",
        busy: bool = False;

    async can with entry {
        await boot();
    }

    async def boot {
        try {
            projResult = await (root spawn ListProjects());
            profile = await fetchProfile();
            if "org_name" not in profile {
                failed = "server";
                retrying = False;
                return;
            }
            existingOrg = str(profile["org_name"]) if profile["org_name"] else "";
            orgName = existingOrg;
            savedOrg = existingOrg;
            existing = projResult.reports[0] if projResult.reports else [];
            if len(existing) > 0 {
                first = existing[0];
                projectName = first.name;
                savedProject = first.name;
                projectId = jid(first);
            }
            made: list[StepView] = [];
            if existingOrg.strip() and len(existing) > 0 {
                flowResult = await (root spawn GetFlowLine(with_counts=False));
                made = flowResult.reports[0] if flowResult.reports else [];
            }
            if len(made) > 0 and not askedStep() {
                navigate("/board");
                return;
            }
            if len(made) == 0 {
                step = "workspace";
            }
        } except Exception as e {
            failed = failureOf(e);
            retrying = False;
            return;
        }
        failed = "";
        retrying = False;
        ready = True;
    }
    def goTo(next: str) {
        step = next;
        showStep(next);
    }
    async def finish {
        ws = await loadWorkspace();
        held = len([p for p in ws["projects"] if int(p.task_total) > 0]) > 0;
        navigate("/board" if held else "/board?new=1");
    }
    async def retry {
        retrying = True;
        await boot();
    }
    async def submit(e: any) {
        e.preventDefault();
        if busy {
            return;
        }
        org = orgName.strip();
        project = projectName.strip();
        orgProblem = "" if org else "Enter a workspace name.";
        projectProblem = ""
            if project
            else "Name your first project, like Website redesign.";
        orgError = orgProblem;
        projectError = projectProblem;
        if orgProblem or projectProblem {
            doc: any = document;
            target: any = doc.getElementById(
                "setup-org" if orgProblem else "setup-project"
            );
            if target {
                target.focus();
            }
            return;
        }
        saveError = "";
        busy = True;
        try {
            if org != savedOrg {
                ok = await patchProfile({"org_name": org});
                if not ok {
                    saveError = "Could not save the workspace name. Try again.";
                    busy = False;
                    return;
                }
                savedOrg = org;
                w: any = window;
                w.dispatchEvent(
                    new(
                        w.CustomEvent, "flowline:org-renamed", {"detail": {"name": org}}
                    ),
                );
            }
            if not projectId or project != savedProject {
                result = await (
                    root spawn SaveProject(project_id=projectId, name=project)
                );
                saved = result.reports[0] if result.reports else None;
                forgetWorkspace();
                if not saved {
                    saveError = "Could not create the project. Try again.";
                    busy = False;
                    return;
                }
                projectId = jid(saved);
                savedProject = project;
            }
            applied = await (root spawn SeedWorkspace());
            fresh = applied.reports[0] if applied.reports else [];
            if len(fresh) > 0 {
                forgetWorkspace();
                busy = False;
                goTo("github");
                return;
            }
            saveError = "The flow line could not be set up. Try again.";
        } except Exception as ex {
            saveError = "Could not set up the workspace. Try again.";
        }
        busy = False;
    }

    def pickStep -> JsxElement {
        if step == "github" {
            return <GithubStep
                key="github"
                projectId={projectId}
                projectName={projectName}
                onNext={lambda { goTo("agents"); }}
                onBack={lambda { goTo("workspace"); }}
            />;
        }
        if step == "agents" {
            return <AgentsStep
                key="agents"
                onNext={lambda { goTo("tests"); }}
                onBack={lambda { goTo("github"); }}
            />;
        }
        if step == "tests" {
            return <TestsStep
                key="tests"
                onDone={finish}
                onBack={lambda { goTo("agents"); }}
            />;
        }
        return <WorkspaceStep
            key="workspace"
            orgName={orgName}
            projectName={projectName}
            orgError={orgError}
            projectError={projectError}
            saveError={saveError}
            busy={busy}
            onOrg={lambda (v: str) {
                orgName = v;
                orgError = "";
            }}
            onProject={lambda (v: str) {
                projectName = v;
                projectError = "";
            }}
            onSubmit={submit}
        />;
    }

    steps = templateSteps();
    return <div
        className="mx-auto flex w-full max-w-[52.5rem] flex-col pb-12 sm:min-h-[calc(100dvh-8rem)] sm:justify-center"
    >
        {
            if failed {
                <div key="failed" className="mx-auto w-full max-w-[440px]">
                    <LoadFailed
                        title="Could not load your workspace"
                        kind={failed}
                        onRetry={retry}
                        retrying={retrying}
                        plain={True}
                    />
                </div>
            } elif not ready {
                <div
                    key="loading"
                    aria-busy="true"
                    className="surface grid grid-cols-1 overflow-hidden rounded-xl md:grid-cols-[minmax(0,1fr)_minmax(0,24rem)]"
                >
                    <div className="flex flex-col gap-6 p-4 sm:p-8">
                        <Skeleton className="h-16 w-full" />
                        <Skeleton className="h-20 w-full" />
                        <Skeleton className="h-20 w-full" />
                        <Skeleton className="h-10 w-full" />
                    </div>
                    <div
                        className="border-t bg-muted p-4 sm:p-8 md:border-t-0 md:border-l"
                    ><Skeleton className="h-80 w-full" /></div>
                </div>
            } else {
                <SetupCard key="card" at={step} steps={steps} body={pickStep()} />
            }
        }
    </div>;
}
