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

impl AgentsPanel(
    agents: list[AgentView],
    loading: bool,
    failKind: str,
    caption: str,
    main: str,
    keys: AiKeys | None,
    onReload: Callable[[], any],
    onChoose: Callable[[str], any],
) -> JsxElement {
    has steps: list[StepView] = [],
        stepsIn: bool = False,
        picked: str = askedAgent(),
        opened: bool = askedAgent() != "",
        drafts: dict[str, str] = {**DRAFTS},
        refused: str = "",
        saving: bool = False;

    async can with entry {
        ws = await loadWorkspace();
        steps = ws["steps"];
        stepsIn = True;
    }
    async def keep(a: AgentView, changes: dict[str, any], said: str) -> str {
        if saving {
            return "Another change is saving. Try again in a moment.";
        }
        saving = True;
        quiet = "commands" in changes;
        wrong = "";
        if not quiet {
            refused = "";
        }
        try {
            answer = await saveAgentEdits(a.id, changes);
            if answer["ok"] {
                forgetWorkspace();
                await onReload();
                if "prompt" in changes {
                    leave(a.id);
                }
                toast.success(said);
            } else {
                wrong = answer["message"];
            }
        } except Exception as e {
            wrong = "Could not save the change. Your text is still here.";
        }
        if wrong and not quiet {
            refused = wrong;
        }
        saving = False;
        return wrong;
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
            refused = "A skill file can't be empty. Write something, or discard the "
                "change.";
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
            onRetry={onReload}
        />;
    }
    if loading or not stepsIn {
        return <Skeleton className="h-96 w-full" />;
    }
    if len(agents) == 0 {
        return <div
            className="surface flex flex-col items-center gap-2 px-6 py-12 text-center"
        >
            <p className="text-reading font-semibold">No agents yet</p>
            <p className="max-w-md text-reading text-muted-foreground">
                    Flowline makes one agent for each role that owns a step of the flow line.
                </p>
        </div>;
    }
    chosen = [a for a in agents if a.id == picked];
    shown = chosen[0] if len(chosen) > 0 else agents[0];
    draft = drafts[shown.id] if shown.id in drafts else None;
    unsaved = [a.id for a in agents if a.id in drafts and drafts[a.id] != a.prompt];
    return <div className="flex min-h-0 flex-1 flex-col">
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
                    caption={caption}
                    main={main}
                    keys={keys}
                    onPick={pick}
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
                    onModel={lambda (model: str) { keep(shown, {"model": model}, "The " + shown.name + " runs on " + runsOn(shown.runner, model)) }}
                    onChoose={lambda { onChoose(shown.id) }}
                    places={editPlaces(shown, steps)}
                    onCommands={lambda (lines: list[str]) { keep(shown, {"commands": lines}, "Saved the " + shown.name + "'s commands") }}
                />
            </div>
        </div>
    </div>;
}
