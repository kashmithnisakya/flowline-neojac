impl costText(usd: float) -> str {
    if usd < 0.01 {
        return "under $0.01";
    }
    return f"${usd:.2f}";
}

impl secondsOf(run: AgentRunView, clock: float) -> int {
    if not run.started_at or run.status == "queued" {
        return 0;
    }
    until = Date.parse(run.finished_at) if run.finished_at else clock;
    return Math.max(0, Math.floor((until - Date.parse(run.started_at)) / 1000));
}

impl RunFacts(run: AgentRunView) -> JsxElement {
    has clock: float = Date.now();

    running = run.status in ["running", "waiting"];
    useEffect(
        lambda -> any {
            timer: any = 0;
            if running {
                timer = window.setInterval(lambda { clock = Date.now(); }, 1000);
            }
            return lambda {
                if timer {
                    window.clearInterval(timer);
                }
            };
        },
        [running],
    );

    facts: list[str] = [];
    if run.attempts > 1 {
        facts.append("Attempt " + str(run.attempts));
    }
    if run.agent {
        facts.append(codingAgent(run.agent));
    }
    if run.model {
        facts.append(run.model.split(":")[-1]);
    }
    spent = secondsOf(run, clock);
    if spent > 0 {
        facts.append(waitedText(spent) + (" so far" if running else ""));
    }
    tokens = run.tokens_in + run.tokens_out;
    if tokens > 0 {
        facts.append(f"{tokens:,} tokens");
    }
    if run.cost_usd > 0 {
        facts.append(costText(run.cost_usd));
    }
    return <p className="num text-meta text-text-tertiary" hidden={len(facts) == 0}>
        {" · ".join(facts)}
    </p>;
}
