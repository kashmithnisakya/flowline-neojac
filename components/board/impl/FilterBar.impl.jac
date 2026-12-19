impl countText(openCount: int, doneCount: int, hiddenCount: int) -> str {
    said = str(openCount) + " open";
    if doneCount >= 0 {
        said = said + ", " + str(doneCount) + " done";
    }
    if hiddenCount > 0 {
        said = said + ", " + str(hiddenCount) + " hidden";
    }
    return said;
}

impl FilterBar(
    members: list[MemberView],
    project: str,
    assignee: str,
    category: str,
    hideDone: bool,
    onAssignee: Callable[[str], any],
    onCategory: Callable[[str], any],
    onHideDone: Callable[[], any],
    categories: list[str] = [],
    spareCategories: list[str] = [],
    tags: list[str] = [],
    tag: str = "All",
    estimate: str = "All",
    onTag: Callable[[str], any] = None,
    onEstimate: Callable[[str], any] = None,
    priority: str = "All",
    onPriority: Callable[[str], any] = None,
    due: str = "All",
    onDue: Callable[[str], any] = None,
    tally: Callable[[str, list[str]], list[int]] = None,
    query: str = "",
    onQuery: Callable[[str], any] = None,
    onClear: Callable[[], any] = None,
    openCount: int = 0,
    doneCount: int = 0,
    doneAll: bool = False,
    hiddenCount: int = 0,
    doneDays: int = 7,
    hideEmpty: bool = False,
    onHideEmpty: Callable[[], any] = None,
    onExpandAll: Callable[[], any] = None,
    onCollapseAll: Callable[[], any] = None,
    sets: any = None,
) -> JsxElement {
    has sheetOpen: bool = False,
        menuOpen: bool = False;

    counting = tally if menuOpen or sheetOpen else None;
    people = [[m.id, m.name] for m in members if not project or project in m.project_ids];
    cats = [[c, c] for c in categories];
    tagRows = [[tg, tg] for tg in tags];
    facets: list[dict[str, any]] = [
        f
        for f in [
            facetOf("assignee", "People", assignee, people, onAssignee, 0, counting),
            facetOf("priority", "Priority", priority, PRIORITY_ROWS, onPriority, 1, counting),
            facetOf("due", "Due", due, DUE_CHOICES, onDue, 1, counting),
            facetOf("estimate", "Estimate", estimate, ESTIMATE_ROWS, onEstimate, 1, counting),
            facetOf(
                "category", "Category", category, cats, onCategory, 2, counting, spareCategories
            ),
            facetOf("tag", "Tag", tag, tagRows, onTag, 2, counting),
        ]
        if len(f["options"]) > 0 or len(f["rest"]) > 0
    ];
    active = [f for f in facets if f["value"] != "All"];
    picked = len(active);
    anything = picked > 0 or bool(query.strip());
    countLabel = countText(
        openCount, -1 if hideDone else doneCount, hiddenCount if anything else 0
    );
    doneLabel = "Done from last " + str(doneDays) + " days";
    countNote = "" if hideDone or doneAll else "Done in the last " + str(doneDays) + " days";

    return <div className="min-w-0 flex-1">
        <div className="hidden flex-wrap items-center gap-2 md:flex">
            <FilterMenu
                facets={facets}
                picked={picked}
                anything={anything}
                countLabel={countLabel}
                open={menuOpen}
                onOpenChange={lambda (o: bool) { menuOpen = o; }}
                onClear={onClear}
            />
            {sets}
            {
                for f in active {
                    <button
                        key={f["label"]}
                        type="button"
                        className="toolbar-filter gap-1!"
                        data-active="true"
                        aria-label={"Clear the " + f["label"].lower() + " filter"}
                        onClick={lambda { f["onChange"]("All") }}
                    >
                        <span className="max-w-44 truncate">
                            {f["label"] + ": " + optionLabel(f["options"], f["value"])}
                        </span>
                        <span aria-hidden="true" className="text-subtle">×</span>
                    </button>
                }
            }
            <div className="ml-auto flex items-center gap-2">
                <BoardSearch query={query} onQuery={onQuery} className="h-[30px] w-[210px]" />
                <DisplayMenu
                    hideDone={hideDone}
                    hideEmpty={hideEmpty}
                    doneLabel={doneLabel}
                    onHideDone={onHideDone}
                    onHideEmpty={onHideEmpty}
                    onExpandAll={onExpandAll}
                    onCollapseAll={onCollapseAll}
                />
                <span
                    data-board-count="true"
                    title={countNote}
                    className="num text-meta whitespace-nowrap text-text-tertiary"
                >{countLabel}</span>
            </div>
        </div>
        <div className="flex items-center gap-2 md:hidden">
            <BoardSearch query={query} onQuery={onQuery} className="h-11 min-w-0 flex-1" />
            <Button
                variant="outline"
                className="h-11 shrink-0 gap-1.5"
                onClick={lambda { sheetOpen = True; }}
            >
                    Filters
                    {
                    if picked > 0 {
                        <span key="n" className="num text-meta text-muted-foreground">
                            {str(picked)}
                        </span>
                    }
                }</Button>
        </div>
        <FilterSheet
            open={sheetOpen}
            facets={facets}
            hideDone={hideDone}
            doneLabel={doneLabel}
            countLabel={countLabel}
            anything={anything}
            onOpenChange={lambda (o: bool) { sheetOpen = o; }}
            onHideDone={onHideDone}
            onClear={onClear}
        />
    </div>;
}
