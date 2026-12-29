impl GithubConnNote(
    avatar: str,
    login: str,
    liveNow: bool,
    lastEventAgo: str,
    syncLine: str,
    stamps: str,
) -> JsxElement {
    return <div className="flex min-w-0 flex-[1_1_200px] items-center gap-3">
        {
            if avatar {
                <img
                    key="pic"
                    src={avatar}
                    alt=""
                    className="size-8 shrink-0 rounded-full border"
                />
            }
        }
        <div className="min-w-0">
            <p className="truncate text-ui font-medium">{"@" + login}</p>
            {
                if liveNow {
                    <p
                        key="live"
                        className="flex items-center gap-1 text-meta text-success"
                        title={stamps}
                    >
                        <span
                            aria-hidden="true"
                            className="size-[7px] shrink-0 rounded-full bg-success"
                        />
                        {"Live · last event " + lastEventAgo}
                    </p>
                } else {
                    <p
                        key="quiet"
                        className="text-meta text-text-secondary"
                        title={stamps}
                    >{syncLine}</p>
                }
            }
        </div>
    </div>;
}

impl GithubConnActions(
    syncing: bool,
    onSync: Callable[[], any],
    onResync: Callable[[], any],
    onDisconnect: Callable[[], any],
) -> JsxElement {
    return <>
        <Button variant="outline" size="sm" onClick={onSync} disabled={syncing}>
            <IconSync />
            {"Syncing…" if syncing else "Sync now"}
        </Button>
        <GithubMenu syncing={syncing} onResync={onResync} onDisconnect={onDisconnect} />
    </>;
}

impl GithubConnBar(note: any = None, actions: any = None) -> JsxElement {
    return <div
        className="surface flex flex-wrap items-center gap-x-3 gap-y-2 bg-bg-elevated px-4 py-3"
        data-github-connection={True}
    >{note}<div className="flex shrink-0 items-center gap-2">{actions}</div></div>;
}
