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

impl page -> JsxPage {
    has ready: bool = False,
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
            profile = await fetchProfile();
            existingOrg = str(profile["org_name"]) if profile["org_name"] else "";
            orgName = existingOrg;
            savedOrg = existingOrg;
            projResult = await (root spawn ListProjects());
            existing = projResult.reports[0] if projResult.reports else [];
            if len(existing) > 0 {
                first = existing[0];
                projectName = first.name;
                savedProject = first.name;
                projectId = jid(first);
            }
            if existingOrg.strip() and len(existing) > 0 {
                flowResult = await (root spawn GetFlowLine(with_counts=False));
                made = flowResult.reports[0] if flowResult.reports else [];
                if len(made) > 0 {
                    navigate("/board");
                    return;
                }
            }
        } except Exception as e {
            saveError = "";
        }
        ready = True;
    }
    async def submit(e: any) {
        e.preventDefault();
        if busy {
            return;
        }
        org = orgName.strip();
        project = projectName.strip();
        orgProblem = "" if org else "Enter a team or company name.";
        projectProblem = "" if project else "Name your first project, like Website redesign.";
        orgError = orgProblem;
        projectError = projectProblem;
        if orgProblem or projectProblem {
            doc: any = document;
            target: any = doc.getElementById("setup-org" if orgProblem else "setup-project");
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
                    new(w.CustomEvent, "flowline:org-renamed", {"detail": {"name": org}})
                );
            }
            if not projectId or project != savedProject {
                result = await (root spawn SaveProject(project_id=projectId, name=project));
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
            applied = await (root spawn ApplyTemplate(template_key=SETUP_TEMPLATE));
            fresh = applied.reports[0] if applied.reports else [];
            if len(fresh) > 0 {
                forgetWorkspace();
                navigate("/board?new=1");
                return;
            }
            saveError = "The flow line could not be set up. Try again.";
        } except Exception as ex {
            saveError = "Could not set up the workspace. Try again.";
        }
        busy = False;
    }

    template = [t for t in FLOW_LINE_TEMPLATES if t["key"] == SETUP_TEMPLATE];
    steps = boardOrder(template[0]["steps"]) if len(template) > 0 else [];
    return <div
        className="mx-auto flex w-full max-w-[440px] flex-col pb-12 sm:min-h-[calc(100dvh-8rem)] sm:justify-center"
    >
        {
            if not ready {
                <div
                    key="loading"
                    aria-busy="true"
                    className="surface flex flex-col gap-6 rounded-xl p-4 sm:p-8"
                >
                    <Skeleton className="h-8 w-72 max-w-full" />
                    <Skeleton className="h-10 w-full" />
                    <Skeleton className="h-10 w-full" />
                    <Skeleton className="h-16 w-full" />
                </div>
            } else {
                <SetupCard
                    key="card"
                    orgName={orgName}
                    projectName={projectName}
                    orgError={orgError}
                    projectError={projectError}
                    saveError={saveError}
                    busy={busy}
                    steps={steps}
                    onOrg={lambda (v: str) {
                        orgName = v;
                        orgError = "";
                    }}
                    onProject={lambda (v: str) {
                        projectName = v;
                        projectError = "";
                    }}
                    onSubmit={submit}
                />
            }
        }
    </div>;
}
