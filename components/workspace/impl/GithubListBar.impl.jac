impl GithubListBar(
    tab: str,
    state: str,
    countNum: str,
    countWord: str,
    listAge: str,
    showAge: bool,
    refreshing: bool,
    refreshBusy: bool,
    onTab: Callable[[str], any],
    onState: Callable[[str], any],
    onRefresh: Callable[[], any],
    children: any = None,
) -> JsxElement {
    return <div
        className="flex flex-wrap items-center gap-2 border-b px-3 py-2 max-lg:gap-y-4"
    >
        <div
            className="inline-flex items-center gap-0.5 rounded-md border bg-muted p-0.5"
        >
            {
                for item in LIST_TABS {
                    <button
                        key={item[0]}
                        type="button"
                        aria-pressed={tab == item[0]}
                        className={"rounded-sm px-3 py-1 text-ui " + ("bg-card font-semibold text-foreground" if tab == item[0] else "text-muted-foreground hover:text-foreground")}
                        onClick={lambda { onTab(item[0]) }}
                    >{item[1]}</button>
                }
            }
        </div>
        <Select value={state} onValueChange={lambda (v: str) { onState(v) }}>
            <SelectTrigger
                className="toolbar-filter"
                aria-label="Filter by state"
                data-active={"true" if state != "open" else "false"}
            ><SelectValue placeholder="State" /></SelectTrigger>
            <SelectContent>
                {
                    for s in ISSUE_STATES {
                        <SelectItem key={s[0]} value={s[0]}>{s[1]}</SelectItem>
                    }
                }
            </SelectContent>
        </Select>
        <span className="text-meta text-subtle">
            <span className="num">{countNum}</span>
            {countWord}
        </span>
        {
            if showAge {
                <span
                    key="age"
                    className="flex items-center gap-1 text-meta text-subtle max-lg:min-h-7"
                >
                    {"· " + listAge}
                    <button
                        type="button"
                        className="rounded-sm px-1 py-0.5 text-meta text-muted-foreground transition-colors duration-150 hover:bg-accent hover:text-foreground disabled:opacity-50"
                        onClick={lambda { onRefresh() }}
                        disabled={refreshBusy}
                        title="Read this list from GitHub again"
                    >{"Refreshing…" if refreshing else "Refresh"}</button>
                </span>
            }
        }
        {children}
    </div>;
}
