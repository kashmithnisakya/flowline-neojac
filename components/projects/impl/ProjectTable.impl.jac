impl ProjectTable(
    projects: list[Project],
    repos: list[RepoView],
    openCounts: dict[str, int],
    countsReady: bool,
    onOpen: Callable[[Project], any],
    onCreate: Callable[[], any] = None,
    placeholder: int = 0,
) -> JsxElement {
    if len(projects) == 0 and placeholder == 0 {
        return <div
            className="surface flex flex-col items-center gap-2 px-6 py-12 text-center"
        >
            <p className="text-reading font-semibold">No projects yet</p>
            <p className="max-w-sm text-reading text-muted-foreground">
                    Tasks, log entries and repositories all belong to a project.
                </p>
        </div>;
    }

    return <div className="surface" aria-busy={placeholder > 0}>
        <div
            className="hidden grid-cols-[minmax(0,1.5fr)_minmax(0,1fr)_72px_40px] items-center gap-x-4 border-b px-3 py-2 text-meta text-muted-foreground md:grid"
        >
            <span>Project</span>
            <span>Repository</span>
            <span className="text-right">Open</span>
            <span />
        </div>
        <ul className="divide-y">
            {
                for i in range(placeholder) {
                    <li
                        key={"ph" + str(i)}
                        className="grid grid-cols-[minmax(0,1fr)_auto] items-center gap-x-4 gap-y-1 px-3 py-3 md:grid-cols-[minmax(0,1.5fr)_minmax(0,1fr)_72px_40px] md:py-2"
                    >
                        <div className="col-start-1 row-start-1 min-w-0">
                            <div className="flex h-5 items-center">
                                <Skeleton
                                    className={"h-3.5 " + ("w-24" if i % 2 else "w-32")}
                                />
                            </div>
                            <div className="flex h-4 items-center">
                                <Skeleton className="h-3 w-40" />
                            </div>
                        </div>
                        <div
                            className="col-start-1 row-start-2 flex min-w-0 flex-wrap items-center gap-x-3 gap-y-1 md:contents"
                        >
                            <div className="min-w-0 md:col-start-2">
                                <Skeleton className="h-3 w-28" />
                            </div>
                            <div className="md:col-start-3 md:justify-self-end">
                                <Skeleton className="h-3 w-12" />
                            </div>
                        </div>
                        <div
                            className="col-start-2 row-span-2 row-start-1 justify-self-end md:col-start-4 md:row-span-1"
                        />
                    </li>
                }
            }
            {
                for p in projects {
                    <li
                        key={jid(p)}
                        className="grid grid-cols-[minmax(0,1fr)_auto] items-center gap-x-4 gap-y-1 px-3 py-3 transition-colors duration-150 hover:bg-accent max-lg:gap-y-2 md:grid-cols-[minmax(0,1.5fr)_minmax(0,1fr)_72px_40px] md:py-2"
                    >
                        <div className="col-start-1 row-start-1 min-w-0">
                            <button
                                type="button"
                                data-open-project={p.name}
                                className="block max-w-full text-left text-ui font-medium max-lg:leading-11 hover:underline"
                                onClick={lambda { onOpen(p) }}
                            ><span className="block truncate">{p.name}</span></button>
                            {
                                if p.description {
                                    <div
                                        key="desc"
                                        className="truncate text-meta text-muted-foreground"
                                    >{p.description}</div>
                                }
                            }
                        </div>
                        <div
                            className="col-start-1 row-start-2 flex min-w-0 flex-wrap items-center gap-x-3 gap-y-1 md:contents"
                        >
                            <div className="min-w-0 md:col-start-2">
                                {
                                    for r in [
                                        x
                                        for x in repos
                                        if x.project_id == jid(p)
                                    ] {
                                        <a
                                            key={r.id}
                                            href={"https://github.com/" + r.full_name}
                                            target="_blank"
                                            rel="noreferrer"
                                            className="num block max-lg:leading-11 text-meta text-muted-foreground underline-offset-2 hover:text-foreground hover:underline"
                                        >
                                            <span className="block truncate">
                                                {r.full_name}
                                            </span>
                                        </a>
                                    }
                                }
                                {
                                    if len([x for x in repos if x.project_id == jid(p)])
                                        == 0
                                    {
                                        <Button
                                            key="link"
                                            variant="outline"
                                            size="sm"
                                            onClick={lambda { onOpen(p) }}
                                        >Link a repository</Button>
                                    }
                                }
                            </div>
                            <div
                                className="text-meta text-muted-foreground md:col-start-3 md:text-right md:text-ui"
                            >
                                {
                                    if countsReady {
                                        <span key="open">
                                            <span className="num">
                                                {str(
                                                    openCounts[jid(p)]
                                                        if jid(p) in openCounts
                                                        else 0,
                                                )}
                                            </span>
                                            {" open"}
                                        </span>
                                    }
                                }
                            </div>
                        </div>
                        <div
                            className="col-start-2 row-span-2 row-start-1 justify-self-end md:col-start-4 md:row-span-1"
                        >
                            <Button
                                variant="ghost"
                                size="sm"
                                aria-label={"Open " + p.name + "'s settings"}
                                onClick={lambda { onOpen(p) }}
                            ><PageIcon name="forward" /></Button>
                        </div>
                    </li>
                }
            }
        </ul>
    </div>;
}
