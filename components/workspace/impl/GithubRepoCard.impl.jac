impl flipsIn(repo: RepoView, startStep: str) -> list[RepoFlip] {
    where = startStep or "the first step";
    return [
        RepoFlip(
            key="auto_sync",
            title="Import new issues",
            detail="New issues become tasks on "
                + where
                + ". Turning this on also brings in the existing ones.",
            on=repo.auto_sync,
        ),
        RepoFlip(
            key="auto_done",
            title="Move tasks to Done",
            detail="When the issue closes or its pull request merges.",
            on=repo.auto_done,
        ),
    ];
}

impl flipsOut(repo: RepoView) -> list[RepoFlip] {
    return [
        RepoFlip(
            key="auto_close",
            title="Close finished issues",
            detail="When the task reaches Done. Moving it back out reopens the issue.",
            on=repo.auto_close,
        ),
        RepoFlip(
            key="label_sync",
            title="Sync labels",
            detail="Adds the flow line's labels as work moves.",
            on=repo.label_sync,
        ),
        RepoFlip(
            key="auto_issue",
            title="Create an issue for each new task",
            detail="In a public repository anyone can read the task title and notes.",
            on=repo.auto_issue,
        ),
    ];
}

impl howMany(flips: list[RepoFlip]) -> str {
    return str(len([f for f in flips if f.on])) + " of " + str(len(flips));
}

impl FlipGroup(
    title: str,
    note: str,
    repo: RepoView,
    flips: list[RepoFlip],
    onFlip: Callable[[str, str, bool], any],
) -> JsxElement {
    return <div
        role="group"
        aria-label={title + ", " + repo.full_name}
        className="min-w-0 flex-[1_1_250px] bg-bg-elevated px-4 py-3"
    >
        <h4 className="text-ui font-semibold">{title}</h4>
        <p className="mb-1 text-meta text-text-tertiary">{note}</p>
        {
            for f in flips {
                <div key={f.key} className="flex min-h-11 items-center gap-3 py-2">
                    <div className="min-w-0 flex-1">
                        <p className="text-ui font-medium">{f.title}</p>
                        <p
                            id={f.key + "-" + repo.id}
                            className="text-meta text-text-secondary"
                        >{f.detail}</p>
                    </div>
                    <Switch
                        checked={f.on}
                        aria-label={f.title + " for " + repo.full_name}
                        aria-describedby={f.key + "-" + repo.id}
                        onCheckedChange={lambda (v: bool) { onFlip(f.key, repo.id, v) }}
                    />
                </div>
            }
        }
    </div>;
}

impl GithubRepoCard(
    repo: RepoView,
    startStep: str,
    startOpen: bool,
    onOpen: Callable[[str], any],
    onFlip: Callable[[str, str, bool], any],
) -> JsxElement {
    has unfolded: bool = startOpen;

    into = flipsIn(repo, startStep);
    out = flipsOut(repo);
    summary = (repo.project_name or "No project")
        + " · "
        + howMany(into)
        + " into Flowline, "
        + howMany(out)
        + " out to GitHub";
    return <section
        className="surface bg-bg-elevated"
        data-repo-card={repo.full_name}
        aria-label={repo.full_name}
    >
        <div className="flex flex-wrap items-center gap-2 py-2 pr-4 pl-2">
            <h3 className="min-w-0 flex-[1_1_240px]">
                <button
                    type="button"
                    aria-expanded={unfolded}
                    className="flex min-h-11 w-full items-center gap-2 rounded-md px-2 text-left"
                    onClick={lambda { unfolded = not unfolded; }}
                >
                    <span className="shrink-0 text-text-secondary">
                        <Chevron facing={"down" if unfolded else "right"} />
                    </span>
                    <span className="min-w-0">
                        <span
                            className="block text-reading font-semibold [overflow-wrap:anywhere]"
                        >{repo.full_name}</span>
                        <span className="block text-meta text-text-secondary">
                            {summary}
                        </span>
                    </span>
                </button>
            </h3>
            <Button
                size="sm"
                variant="outline"
                className="max-sm:ml-[30px]"
                aria-label={"Import issues from " + repo.full_name}
                onClick={lambda { onOpen(repo.id) }}
            >Import issues</Button>
        </div>
        {
            if unfolded {
                <div
                    key="flips"
                    className="flex flex-wrap gap-px overflow-hidden rounded-b-md border-t bg-border"
                >
                    <FlipGroup
                        title="Into Flowline"
                        note="GitHub changes your tasks"
                        repo={repo}
                        flips={into}
                        onFlip={onFlip}
                    />
                    <FlipGroup
                        title="Out to GitHub"
                        note="Your tasks change GitHub"
                        repo={repo}
                        flips={out}
                        onFlip={onFlip}
                    />
                </div>
            }
        }
    </section>;
}
