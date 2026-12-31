impl emptyText(run: AgentRunView) -> str {
    if run.status == "queued" {
        return "No steps yet. They show here once the run starts.";
    }
    if run.status in ["running", "waiting"] {
        return "No steps yet. The run is starting.";
    }
    return "This run ended before its first step.";
}

impl RunSteps(run: AgentRunView, rows: list[RunEventView]) -> JsxElement {
    has showAll: bool = False;

    moments = timeline(rows);
    said = "";
    for m in moments {
        said = m.text if m.kind == "message" else said;
    }
    answer = run.summary
        if run.status == "done" and not sameWords(said, run.summary)
        else "";
    over = max(0, len(moments) - LATEST);
    shown = moments if showAll else moments[over:];
    return <section className="grid grid-cols-1 gap-2" aria-label="Steps">
        {
            if over > 0 {
                <button
                    key="more"
                    type="button"
                    tabIndex={0}
                    className="min-h-11 justify-self-start text-meta text-text-secondary underline underline-offset-2 hover:text-text-primary lg:min-h-0"
                    onClick={lambda { showAll = not showAll; }}
                >
                    {"Show only the latest"
                        if showAll
                        else "Show " + str(over) + " earlier"}
                </button>
            }
        }
        {
            if len(moments) == 0 and not answer {
                <p key="none" className="text-text-tertiary">{emptyText(run)}</p>
            }
        }
        <ol
            className="grid grid-cols-1 gap-2"
            hidden={len(moments) == 0 and not answer}
        >
            {
                for m in shown {
                    <RunStep
                        key={m.key}
                        moment={m}
                        live={run.status in ["running", "waiting"] and m.row.attempt == run.attempts}
                        asking={run.status == "waiting" and m.row.ref == run.ask.ref}
                    />
                }
            }
            {
                if answer {
                    <li key="answer" data-moment="message">
                        <Markdown text={answer} className="overflow-x-auto" />
                    </li>
                }
            }
        </ol>
    </section>;
}
