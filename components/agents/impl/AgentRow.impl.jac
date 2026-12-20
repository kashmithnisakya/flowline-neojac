impl AgentRow(
    agent: AgentView,
    steps: list[StepView],
    sandbox: bool,
    picked: bool,
    busy: bool,
    onPick: Callable[[], any],
    onToggle: Callable[[bool], any],
) -> JsxElement {
    wakes = stepsText(agent.steps, steps);
    dead = not sandbox and not agent.enabled;
    today = <span className="num text-ui text-muted-foreground">
        {str(agent.today) + (" run" if agent.today == 1 else " runs")}
    </span>;
    if agent.working > 0 {
        today = <span className="ai-chip">
            <AiMark running={True} />
            {str(agent.working) + " working"}
        </span>;
    }
    return <div
        role="row"
        data-agent-row={agent.id}
        className={"grid grid-cols-[minmax(0,1fr)_auto] items-center gap-x-4 gap-y-1 px-3 py-2 " + AGENT_COLS + (" bg-accent" if picked else "")}
    >
        <div role="cell" className="min-w-0">
            <button
                type="button"
                aria-pressed={picked}
                className="flex max-w-full text-left text-ui font-medium hover:underline"
                onClick={lambda { onPick() }}
            ><span className="truncate">{agent.name}</span></button>
            <div className="meta truncate md:hidden">{wakes + " · " + modelShort(agent.model)}</div>
        </div>
        <span role="cell" className="hidden truncate text-ui md:block">{wakes}</span>
        <span role="cell" className="hidden truncate text-ui text-muted-foreground md:block">
            {codingAgent(agent.runner)}
        </span>
        <span role="cell" className="hidden truncate text-ui md:block">
            {modelShort(agent.model)}
        </span>
        <span role="cell" className="hidden md:block">{today}</span>
        <span
            role="cell"
            title={NO_HOST if dead else None}
            className="col-start-2 row-start-1 flex justify-end md:col-start-auto md:row-start-auto"
        >
            <Switch
                aria-label={"Turn the " + agent.name + " agent on"}
                aria-describedby={"why-" + agent.id if dead else None}
                checked={agent.enabled}
                disabled={busy or dead}
                onCheckedChange={lambda (v: bool) { onToggle(v) }}
            />
            {
                if dead {
                    <span key="why" id={"why-" + agent.id} className="sr-only">{NO_HOST}</span>
                }
            }
        </span>
    </div>;
}
