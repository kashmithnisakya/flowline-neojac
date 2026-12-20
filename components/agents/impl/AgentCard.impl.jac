impl repoNameOf(repos: list[RepoView], id: str) -> str {
    for r in repos {
        if r.id == id {
            return r.full_name;
        }
    }
    return "the task's own";
}

impl AgentCard(agent: AgentView, repos: list[RepoView], onEdit: Callable[[], any]) -> JsxElement {
    said = ", ".join(agent.commands) if len(agent.commands) > 0 else "";
    return <section
        className="surface flex flex-col gap-3 p-4"
        aria-label={agent.name + " agent"}
        data-agent-card={agent.id}
    >
        <div className="flex items-center gap-2">
            <AiMark />
            <h3 className="text-ui font-semibold">{agent.name}</h3>
            <Button variant="ghost" size="sm" onClick={lambda { onEdit() }}>Edit</Button>
        </div>
        <p className="line-clamp-2 text-ui text-muted-foreground">
            {"Brief: " + (agent.prompt or "none yet")}
        </p>
        <div className="flex flex-wrap items-center gap-x-6 gap-y-2">
            <dl className="flex min-w-0 flex-1 flex-wrap gap-x-6 gap-y-1 text-ui">
                <div className="flex min-w-0 gap-2">
                    <dt className="text-text-secondary">Repository</dt>
                    <dd className="truncate">{repoNameOf(repos, agent.repo_id)}</dd>
                </div>
                <div className="flex min-w-0 gap-2">
                    <dt className="text-text-secondary">Commands</dt>
                    <dd className={"truncate " + ("font-mono" if said else "")}>
                        {said or "none"}
                    </dd>
                </div>
            </dl>
            <Button asChild={True} variant="outline" size="sm">
                <Link to={"/agent?id=" + agent.id}>Open canvas</Link>
            </Button>
        </div>
    </section>;
}
