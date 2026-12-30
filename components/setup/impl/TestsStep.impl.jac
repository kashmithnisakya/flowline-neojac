impl TestsStep(onDone: Callable[[], any], onBack: Callable[[], any]) -> JsxElement {
    has loading: bool = True,
        agent: AgentView | None = None,
        place: str = "",
        text: str = "",
        busy: bool = False,
        problem: str = "";

    async can with entry {
        ws = await loadWorkspace();
        guide: any = ws["guide"];
        wanted = str(guide.tests_agent) if guide else "";
        found: AgentView | None = None;
        if wanted {
            try {
                read = await (root spawn ListAgents());
                hits = [
                    a
                    for a in (read.reports[0] if read.reports else [])
                    if a.id == wanted
                ];
                found = hits[0] if len(hits) > 0 else None;
            } except Exception as e {
                problem = "Could not read the agents.";
            }
        }
        agent = found;
        place = str(guide.tests_step) if guide else "";
        loading = False;
    }
    async def save {
        busy = True;
        problem = await saveTests(agent, text, place) if agent is not None else "";
        busy = False;
        if not problem {
            launch(onDone());
        }
    }

    state = "loading"
        if loading
        else (
            "none"
                if agent is None
                else ("saved" if len(agent.commands) > 0 else "field")
        );
    return <div data-setup-tests={state} className="flex flex-col gap-6">
        <StepTitle
            title={"Let " + (place or "a run") + " test its change"}
            sub={"A run on " + (place or "a step") + " changes the code, and once you say yes it opens a pull request. Name the command that runs your tests, so a run can check its own change."}
        />
        {
            if state == "loading" {
                <Skeleton key="wait" className="h-20 w-full" />
            } elif state == "field" {
                <SetupField
                    key="field"
                    id="setup-tests"
                    label="Test command"
                    value={text}
                    placeholder="npm test"
                    hint="It runs in the repository without asking. Runs on its own stays off: a person says yes before anything is pushed."
                    error={problem}
                    mono={True}
                    first={True}
                    onChange={lambda (v: str) {
                        text = v;
                        problem = "";
                    }}
                />
            } elif state == "saved" {
                <p key="saved" className="text-reading text-text-secondary">
                    {place + " may run " + ", ".join(agent.commands) + "."}
                </p>
            } else {
                <p key="none" className="text-reading text-text-secondary">
                    No role on this flow line changes code, so there is nothing to test.
                </p>
            }
        }
        <StepFoot
            act="Open the board"
            busy={busy or loading}
            onAct={save}
            skipLabel={"Skip" if state == "field" else ""}
            onSkip={onDone}
            onBack={onBack}
        />
    </div>;
}
