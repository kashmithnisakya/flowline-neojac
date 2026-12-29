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

    shown = runFacts(run, clock);
    return <p
        className="num text-meta text-text-tertiary"
        hidden={len(shown) == 0}
        data-run-facts
    >
        {
            for (i, fact) in enumerate(shown) {
                <span key={fact}>
                    {" · " if i > 0 else ""}
                    <span className="whitespace-nowrap">{fact}</span>
                </span>
            }
        }
    </p>;
}
