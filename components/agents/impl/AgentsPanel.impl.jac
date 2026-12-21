impl focusSoon(id: str, tries: int = 10) {
    window.setTimeout(
        lambda {
            found: any = document.getElementById(id);
            if bool(found) and bool(found.checkVisibility()) {
                found.focus();
            } elif tries > 0 {
                focusSoon(id, tries - 1);
            }
        },
        16,
    );
}

impl AgentsPanel(sandbox: bool, keyed: bool, ready: bool) -> JsxElement {
    has agents: list[AgentView] = [],
        steps: list[StepView] = [],
        loading: bool = True,
        failKind: str = "",
        picked: str = "",
        opened: bool = False,
        drafts: dict[str, str] = {**DRAFTS},
        refused: str = "",
        saving: bool = False,
        busyId: str = "";

    async can with entry {
        await together([loadSteps(), loadAgents()]);
        loading = False;
    }
    async can with [keyed, ready] entry {
        if ready and not keyed {
            await followKey();
        }
    }

    async def followKey {
        if len([a for a in agents if a.enabled]) > 0 {
            await loadAgents();
        }
    }
    async def loadSteps {
        ws = await loadWorkspace();
        steps = ws["steps"];
    }
    async def loadAgents {
        try {
            read = await (root spawn ListAgents(today=todayIso()));
            agents = read.reports[0] if read.reports else [];
            failKind = "";
        } except Exception as e {
            if len(agents) == 0 {
                failKind = failureOf(e);
            } else {
                toast.error("Could not load the agents");
            }
        }
    }
    async def toggle(id: str, wanted: bool) {
        busyId = id;
        try {
            result = await (root spawn SetAgentEnabled(agent_id=id, enabled=wanted));
            answer: any = result.reports[0] if result.reports else None;
            if answer and not answer["ok"] {
                toast.error(answer["message"]);
            }
            forgetWorkspace();
            await loadAgents();
        } except Exception as e {
            toast.error("Could not change that agent");
        }
        busyId = "";
    }
    async def keep(a: AgentView, changes: dict[str, any], said: str) {
        if saving {
            return;
        }
        saving = True;
        refused = "";
        try {
            answer = await saveAgentEdits(a.id, changes);
            if answer["ok"] {
                forgetWorkspace();
                await loadAgents();
                if "prompt" in changes {
                    leave(a.id);
                }
                toast.success(said);
            } else {
                refused = answer["message"];
            }
        } except Exception as e {
            refused = "Could not save the change. Your text is still here.";
        }
        saving = False;
    }
    def write(id: str, text: str) {
        DRAFTS[id] = text;
        drafts = {**DRAFTS};
        refused = "";
    }
    def leave(id: str) {
        if id in DRAFTS {
            del DRAFTS[id];
        }
        drafts = {**DRAFTS};
        refused = "";
        focusSoon("skill-edit");
    }
    def replace(id: str, text: str) {
        write(id, text);
        focusSoon("skill-text");
    }
    def save(a: AgentView) {
        text = drafts[a.id].strip();
        if text {
            launch(keep(a, {"prompt": text}, "Saved the " + a.name + "'s skill file"));
        } else {
            refused = "A skill file can't be empty. Write something, or discard the change.";
        }
    }
    def pick(id: str) {
        picked = id;
        opened = True;
        refused = "";
        focusSoon("skill-back");
    }

    if failKind {
        return <LoadFailed
            title="Could not load the agents"
            kind={failKind}
            onRetry={loadAgents}
        />;
    }
    if loading {
        return <Skeleton className="h-96 w-full" />;
    }
    if len(agents) == 0 {
        return <div className="surface flex flex-col items-center gap-2 px-6 py-12 text-center">
            <p className="text-reading font-semibold">No agents yet</p>
            <p className="max-w-md text-reading text-muted-foreground">
                    Flowline makes one agent for each role that owns a step of the flow line.
                </p>
        </div>;
    }
    chosen = [a for a in agents if a.id == picked];
    shown = chosen[0] if len(chosen) > 0 else agents[0];
    draft = drafts[shown.id] if shown.id in drafts else None;
    blockedBy = "" if not ready else ("no-host" if not sandbox else ("" if keyed else "ai-key"));
    unsaved = [a.id for a in agents if a.id in drafts and drafts[a.id] != a.prompt];
    return <div className="flex min-h-0 flex-1 flex-col gap-4">
        {
            if ready and not sandbox {
                <p
                    key="nohost"
                    id="no-host"
                    data-no-host="true"
                    className="surface flex shrink-0 items-start gap-2 border-warning/60 bg-bg-elevated p-3 text-ui"
                ><WarnIcon size={16} className="mt-0.5 shrink-0 text-warning" />
                    This server is not set up to run agents, so none can be turned on.
                </p>
            }
        }
        <div
            data-agents="true"
            className="surface flex min-h-0 flex-1 flex-col overflow-clip @min-[44rem]:grid @min-[44rem]:grid-cols-[17rem_minmax(0,1fr)]"
        >
            <div
                className={"min-h-0 @min-[44rem]:block @min-[44rem]:border-r lg:@min-[44rem]:overflow-y-auto" + (" hidden" if opened else "")}
            >
                <RoleList
                    agents={agents}
                    steps={steps}
                    picked={shown.id}
                    unsaved={unsaved}
                    busyId={busyId}
                    blockedBy={blockedBy}
                    onPick={pick}
                    onToggle={toggle}
                />
            </div>
            <div
                className={"min-h-0 min-w-0 @min-[44rem]:flex" + (" flex" if opened else " hidden")}
            >
                <SkillPane
                    key={shown.id}
                    agent={shown}
                    draft={draft}
                    refused={refused}
                    saving={saving}
                    onBack={lambda {
                        opened = False;
                        focusSoon("role-" + shown.id);
                    }}
                    onEdit={lambda { replace(shown.id, shown.prompt); }}
                    onText={lambda (text: str) { write(shown.id, text); }}
                    onReplace={lambda (text: str) { replace(shown.id, text); }}
                    onDiscard={lambda { leave(shown.id); }}
                    onSave={lambda { save(shown); }}
                    onModel={lambda (model: str) { keep(shown, {"model": model}, shown.name + " runs on " + modelShort(model)) }}
                />
            </div>
        </div>
    </div>;
}
