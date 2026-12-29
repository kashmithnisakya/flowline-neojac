impl RepoPicker(
    open: bool,
    query: str,
    rows: list[GhRepoRow],
    loading: bool,
    projects: list[Project],
    projectId: str,
    attaching: str,
    onQuery: Callable[[str], any],
    onProject: Callable[[str], any],
    onAttach: Callable[[str], any],
    onOpenChange: Callable[[bool], any],
    hasMore: bool = False,
    loadingMore: bool = False,
    onMore: Callable[[], any] = None,
) -> JsxElement {
    needle = query.strip().lower();
    shown = [r for r in rows if needle in r.full_name.lower()] if needle else rows;
    return <Dialog open={open} onOpenChange={onOpenChange}>
        <DialogContent className="bg-card sm:max-w-2xl">
            <DialogHeader>
                <DialogTitle className="section-title">
                        Add a repository
                    </DialogTitle>
            </DialogHeader>
            <div className="flex flex-col gap-3">
                <Input
                    className="h-8"
                    aria-label="Filter by name"
                    placeholder="Filter by name"
                    value={query}
                    onChange={lambda (e: any) { onQuery(e.target.value) }}
                />
                <div className="flex flex-col gap-2">
                    <Label htmlFor="repo-project">Issues land in</Label>
                    <Select value={projectId} onValueChange={onProject}>
                        <SelectTrigger
                            id="repo-project"
                            className="h-8 max-lg:min-h-11"
                        ><SelectValue placeholder="Pick a project" /></SelectTrigger>
                        <SelectContent>
                            {
                                for p in projects {
                                    <SelectItem key={jid(p)} value={jid(p)}>
                                        {p.name}
                                    </SelectItem>
                                }
                            }
                        </SelectContent>
                    </Select>
                    {
                        if not projectId {
                            <p key="need" className="text-meta text-muted-foreground">
                                Pick the project first, then add a repository.
                            </p>
                        }
                    }
                </div>
            </div>
            <div className="surface max-h-80 overflow-y-auto">
                {
                    if loading {
                        <div key="loading" className="flex flex-col divide-y">
                            {
                                for i in [0, 1, 2] {
                                    <div
                                        key={"sk-" + str(i)}
                                        className="flex items-center gap-3 px-3 py-3"
                                    >
                                        <Skeleton className="h-4 w-40 max-w-full" />
                                        <Skeleton
                                            className="ml-auto h-7 w-16 shrink-0"
                                        />
                                    </div>
                                }
                            }
                        </div>
                    } else {
                        <div key="list" className="flex flex-col">
                            {
                                if len(rows) == 0 {
                                    <div
                                        key="empty"
                                        className="flex flex-col items-center gap-2 px-6 py-12 text-center"
                                    >
                                        <p className="text-reading font-semibold">
                                        Nothing here to add
                                    </p>
                                        <p
                                            className="max-w-sm text-ui text-muted-foreground"
                                        >{"Only repositories you granted the App show "
                                                "up. Grant more from your "}<a
                                                href="https://github.com/settings/installations"
                                                target="_blank"
                                                rel="noreferrer"
                                                className="text-primary underline-offset-2 hover:underline"
                                            >
                                            GitHub installation settings
                                        </a>
                                        .
                                    </p>
                                    </div>
                                }
                            }
                            {
                                if len(rows) > 0 and len(shown) == 0 {
                                    <p
                                        key="nomatch"
                                        className="px-6 py-8 text-center text-ui text-muted-foreground"
                                    >
                                        {"No repository in this list matches “"
                                            + query.strip()
                                            + "”."}
                                    </p>
                                }
                            }
                            <ul className="divide-y">
                                {
                                    for r in shown {
                                        <li
                                            key={r.full_name}
                                            className="flex items-center gap-3 px-3 py-3"
                                        >
                                            <div className="min-w-0 flex-1">
                                                <div
                                                    className="flex items-center gap-2"
                                                >
                                                    <span
                                                        className="num truncate text-ui font-medium"
                                                    >{r.full_name}</span>
                                                    {
                                                        if r.private {
                                                            <span
                                                                key="priv"
                                                                className="shrink-0 text-meta text-subtle"
                                                            >
                                                        Private
                                                    </span>
                                                        }
                                                    }
                                                </div>
                                                {
                                                    if r.description {
                                                        <p
                                                            key="desc"
                                                            className="truncate text-meta text-muted-foreground"
                                                        >{r.description}</p>
                                                    }
                                                }
                                            </div>
                                            {
                                                if r.attached {
                                                    <span
                                                        key="on"
                                                        className="flex shrink-0 items-center gap-1 text-meta text-muted-foreground"
                                                    ><IconCheck
                                                            className="text-success"
                                                        />
                                                Added
                                            </span>
                                                } else {
                                                    <Button
                                                        key="add"
                                                        variant="outline"
                                                        size="sm"
                                                        className="shrink-0"
                                                        onClick={lambda { onAttach(r.full_name) }}
                                                        disabled={bool(attaching) or not projectId}
                                                        title={"" if projectId else "Pick the project its issues land in first"}
                                                    >
                                                        {
                                                            if attaching
                                                                == r.full_name
                                                            {
                                                                <Spinner key="sp" />
                                                            }
                                                        }
                                                        {"Adding…"
                                                            if attaching == r.full_name
                                                            else "Add"}
                                                    </Button>
                                                }
                                            }
                                        </li>
                                    }
                                }
                            </ul>
                            {
                                if hasMore or loadingMore {
                                    <button
                                        key="more"
                                        type="button"
                                        disabled={loadingMore}
                                        className="border-t py-2 text-meta text-muted-foreground transition-colors duration-150 hover:bg-accent hover:text-foreground disabled:opacity-60"
                                        onClick={lambda {
                                            if onMore {
                                                launch(onMore());
                                            }
                                        }}
                                    >
                                        {"Loading…"
                                            if loadingMore
                                            else "More repositories from GitHub"}
                                    </button>
                                }
                            }
                        </div>
                    }
                }
            </div>
        </DialogContent>
    </Dialog>;
}
