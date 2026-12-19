impl repoNameOf(repos: list[RepoView], id: str) -> str {
    for r in repos {
        if r.id == id {
            return r.full_name;
        }
    }
    return "the task's own";
}

impl AgentCard(agent: AgentView, repos: list[RepoView], onEdit: Callable[[], any]) -> JsxElement {
    said = ", ".join(agent.commands) if len(agent.commands) > 0 else "none";
    return <section
        className="surface flex flex-col gap-2 p-4"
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
        <div className="flex flex-wrap items-center gap-2">
            <span className="inline-flex h-7 items-center rounded-sm border px-2 text-ui">
                {"Repository: " + repoNameOf(repos, agent.repo_id)}
            </span>
            <span
                className="inline-flex h-7 max-w-full items-center gap-1 rounded-sm border px-2 text-ui"
            >
                Commands:
                <span className="truncate font-mono">{said}</span></span>
            <Link
                to={"/agent?id=" + agent.id}
                className="inline-flex h-7 items-center rounded-sm border px-2 text-ui hover:bg-accent"
            >
                    Open canvas
                </Link>
        </div>
    </section>;
}
