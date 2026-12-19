impl AgentRow(
    agent: AgentView,
    roleName: str,
    steps: list[StepView],
    models: list[list[str]],
    sandbox: bool,
    busy: bool,
    onToggle: Callable[[bool], any],
    onEdit: Callable[[], any],
    onDelete: Callable[[], any],
) -> JsxElement {
    status = statusOf(agent, models, sandbox);
    needs = status[1] == "warn";
    return <li
        className="grid grid-cols-1 items-center gap-x-4 gap-y-2 px-3 py-2.5 hover:bg-accent md:grid-cols-[minmax(0,1.3fr)_minmax(0,1fr)_minmax(0,1.2fr)_minmax(0,1fr)_auto] md:py-2"
    >
        <div className="flex min-w-0 items-center gap-2">
            <AiMark />
            <div className="min-w-0">
                <div className="truncate text-[13.5px] font-medium">{agent.name}</div>
                <div className="meta truncate md:hidden">
                    {roleName + " · " + whenText(agent.event, agent.steps, steps)}
                </div>
            </div>
        </div>
        <span className="hidden truncate text-[13px] md:block">{roleName}</span>
        <span className="hidden truncate text-[13px] text-muted-foreground md:block">
            {whenText(agent.event, agent.steps, steps)}
        </span>
        <span className="hidden truncate text-[13px] text-muted-foreground md:block">
            {modelLabel(agent.model, models)}
        </span>
        <div className="flex items-center gap-2 md:col-start-5 md:row-start-1 md:justify-self-end">
            <span
                className={"ai-chip ai-chip-settled" + (" border-warning/60! text-text-primary!" if needs else "")}
            >{status[0]}</span>
            <Switch
                aria-label={"Turn " + agent.name + " on"}
                checked={agent.enabled}
                disabled={busy or needs}
                onCheckedChange={lambda (v: bool) { onToggle(v) }}
            />
            <Link
                to={"/agent?id=" + agent.id}
                className="inline-flex h-7 items-center rounded-sm border px-2 text-[13px] hover:bg-accent"
            >
                    Canvas
                </Link>
            <Button variant="ghost" size="sm" onClick={lambda { onEdit() }}>
                    Edit
                </Button>
            <Button
                variant="ghost"
                size="sm"
                className="text-destructive"
                onClick={lambda { onDelete() }}
            >
                    Delete
                </Button>
        </div>
    </li>;
}
