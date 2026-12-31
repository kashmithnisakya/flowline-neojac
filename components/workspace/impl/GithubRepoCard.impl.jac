impl howMany(flags: list[bool]) -> str {
    return str(len([f for f in flags if f])) + " of " + str(len(flags));
}

impl GithubRepoCard(repo: RepoView, onOpen: Callable[[str], any]) -> JsxElement {
    summary = (repo.project_name or "No project")
        + " · "
        + howMany([repo.auto_sync, repo.auto_done])
        + " from GitHub, "
        + howMany([repo.auto_close, repo.label_sync, repo.auto_issue])
        + " to GitHub";
    return <section
        className="surface flex flex-wrap items-center gap-2 bg-bg-elevated px-4 py-3"
        data-repo-card={repo.full_name}
        aria-label={repo.full_name}
    >
        <div className="min-w-0 flex-[1_1_240px]">
            <h3 className="text-reading font-semibold [overflow-wrap:anywhere]">
                {repo.full_name}
            </h3>
            <p className="text-meta text-text-secondary">{summary}</p>
        </div>
        {
            if repo.project_id {
                <Button key="switches" asChild={True} size="sm" variant="ghost">
                    <Link
                        to={"/project?id=" + repo.project_id}
                        aria-label={"Switches for " + repo.full_name}
                        data-repo-switches-link={repo.full_name}
                    >Switches</Link>
                </Button>
            }
        }
        <Button
            size="sm"
            variant="outline"
            aria-label={"Import issues from " + repo.full_name}
            onClick={lambda { onOpen(repo.id) }}
        >Import issues</Button>
    </section>;
}
