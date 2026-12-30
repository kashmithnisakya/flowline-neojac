impl AgentsStep(onNext: Callable[[], any], onBack: Callable[[], any]) -> JsxElement {
    has loading: bool = True,
        keys: AiKeys | None = None,
        started: bool = False,
        runner: str = str(ACP_AGENTS[0]["key"]),
        busy: bool = False,
        refused: str = "";

    async can with entry {
        try {
            listed = await (root spawn ListAiKeys());
            keys = listed.reports[0] if listed.reports else None;
            read = await (root spawn GetAiSettings());
            settings: any = read.reports[0] if read.reports else None;
            if settings {
                started = bool(settings.enabled);
                runner = settings.runner or runner;
            }
        } except Exception as e {
            refused = "Could not read how the agents are set up.";
        }
        loading = False;
    }
    async def start(picked: str, key: str) {
        busy = True;
        refused = "";
        try {
            result = await (root spawn StartAgents(runner=picked, api_key=key));
            answer: any = result.reports[0] if result.reports else None;
            if answer and answer["ok"] {
                forgetWorkspace();
                toast.success("Your agents have started");
                busy = False;
                launch(onNext());
                return;
            }
            refused = answer["message"] if answer else "Could not start the agents.";
        } except Exception as e {
            refused = "Could not start the agents. Try again.";
        }
        busy = False;
    }

    state = agentsState(started, runner, keys, 0, 0)
        if keys is not None
        else ("loading" if loading else "failed");
    words = agentsWords(state, runner, 0, 0, 0, 0);
    keyed = state in ["no-key", "ready"];
    said = words.title + ". " + words.note
        if state in ["no-host", "no-secrets"]
        else "Your agents are on. They run on " + codingAgent(runner) + ".";
    return <div data-setup-agents={state} className="flex flex-col gap-6">
        <StepTitle
            title="An agent for every role"
            sub="Each role on your flow line gets an agent that wakes when a task lands on its step. Pick what they run on."
        />
        {
            if state == "loading" {
                <Skeleton key="wait" className="h-32 w-full" />
            } elif keyed {
                <AgentsKey
                    key="key"
                    runner={runner}
                    keys={keys}
                    busy={busy}
                    onRunner={lambda (picked: str) { runner = picked; }}
                    onStart={start}
                />
            } elif state != "failed" {
                <p key="say" className="text-reading text-text-secondary">{said}</p>
            }
        }
        {
            if refused {
                <div key="err" role="alert"><ErrorNote message={refused} /></div>
            }
        }
        <StepFoot
            act={"" if keyed else "Continue"}
            busy={busy or loading}
            onAct={onNext}
            skipLabel={"Not now: agents stay off" if keyed else ""}
            onSkip={onNext}
            onBack={onBack}
        />
    </div>;
}
