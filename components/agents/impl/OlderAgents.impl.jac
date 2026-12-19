impl OlderAgents(agents: list[AgentView]) -> JsxElement {
    return <section className="surface" aria-label="Older agents">
        <div className="flex min-h-10 items-center border-b px-3">
            <h3 className="text-ui font-semibold">Older agents</h3>
        </div>
        <p className="meta px-3 pt-2">
                Made by hand before each role had its own agent. They no longer run.
            </p>
        <ul className="flex flex-wrap gap-2 px-3 pt-2 pb-3">
            {
                for a in agents {
                    <li
                        key={a.id}
                        className="inline-flex h-7 items-center rounded-sm border px-2 text-ui text-muted-foreground"
                    >{a.name}</li>
                }
            }
        </ul>
    </section>;
}
