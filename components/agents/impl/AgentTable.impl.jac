impl AgentTable(
    agents: list[AgentView],
    steps: list[StepView],
    sandbox: bool,
    picked: str,
    busyId: str,
    loading: bool,
    onPick: Callable[[str], any],
    onToggle: Callable[[str, bool], any],
) -> JsxElement {
    if loading {
        return <Skeleton className="h-40 w-full" />;
    }
    if len(agents) == 0 {
        return <div className="surface flex flex-col items-center gap-2 px-6 py-10 text-center">
            <p className="text-reading font-semibold">No agents yet</p>
            <p className="max-w-md text-reading text-muted-foreground">
                    Flowline makes one agent for each role that owns a step of the flow line.
                </p>
        </div>;
    }
    return <div className="surface" role="table" aria-label="Agents">
        <div
            role="row"
            className={"hidden items-center gap-x-4 border-b px-3 py-2 text-meta text-muted-foreground md:grid " + AGENT_COLS}
        >
            <span role="columnheader">Role</span>
            <span role="columnheader">Wakes on</span>
            <span role="columnheader">Agent</span>
            <span role="columnheader">Model</span>
            <span role="columnheader">Today</span>
            <span role="columnheader" className="text-right">On</span>
        </div>
        <div role="rowgroup" className="divide-y">
            {
                for a in agents {
                    <AgentRow
                        key={a.id}
                        agent={a}
                        steps={steps}
                        sandbox={sandbox}
                        picked={a.id == picked}
                        busy={busyId == a.id}
                        onPick={lambda { onPick(a.id) }}
                        onToggle={lambda (v: bool) { onToggle(a.id, v) }}
                    />
                }
            }
        </div>
    </div>;
}
