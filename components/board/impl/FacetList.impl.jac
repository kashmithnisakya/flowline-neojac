impl FacetList(facet: dict[str, any]) -> JsxElement {
    has showRest: bool = False;

    held: str = facet["value"];
    rest: list[list[str]] = facet["rest"];
    options: list[list[str]] = facet["options"] + [
        r
        for r in rest
        if showRest or r[0] == held
    ];
    counts: list[int] = facet["counts"] + [
        facet["restCounts"][at]
        for (at, r) in enumerate(rest)
        if showRest or r[0] == held
    ];
    onChange: any = facet["onChange"];
    stop = 0;
    for (i, o) in enumerate(options) {
        if o[0] == held {
            stop = i;
        }
    }

    def onKeys(e: KeyboardEvent) {
        target: any = e.target;
        row: any = target.closest("[role=option]")
            if target and target.closest
            else None;
        box: any = e.currentTarget;
        if not row or not box {
            return;
        }
        rows: any = box.querySelectorAll("[role=option]");
        last = int(rows.length) - 1;
        to = int(row.getAttribute("data-at"));
        if e.key == "ArrowDown" {
            to = to + 1;
        } elif e.key == "ArrowUp" {
            to = to - 1;
        } elif e.key == "Home" {
            to = 0;
        } elif e.key == "End" {
            to = last;
        } else {
            return;
        }
        e.preventDefault();
        if to >= 0 and to <= last {
            rows[to].focus();
        }
    }

    more = str(len(rest)) + " more";
    return <div className="flex min-w-0 flex-col gap-1">
        <div
            className={"flex items-center justify-between gap-2 px-2 text-meta text-text-secondary" + (" max-lg:min-h-11" if len(rest) > 0 else "")}
        >
            <span className="font-medium">{facet["label"]}</span>
            {
                if len(rest) > 0 {
                    <button
                        key="rest"
                        type="button"
                        tabIndex={0}
                        aria-expanded={showRest}
                        aria-label={"Fewer: hide those with no task here" if showRest else more + " with no task here"}
                        title={"Hide those with no task here" if showRest else more + " with no task here"}
                        className="min-w-14 rounded-sm text-right underline-offset-2 hover:text-text-primary hover:underline max-lg:min-h-11"
                        onClick={lambda { showRest = not showRest; }}
                    >{"Fewer" if showRest else more}</button>
                }
            }
        </div>
        {
            if len(options) > 0 {
                <div
                    key="list"
                    role="listbox"
                    aria-label={facet["label"]}
                    data-facet={facet["key"]}
                    onKeyDown={onKeys}
                    className="flex flex-col"
                >
                    {
                        for (i, o) in enumerate(options) {
                            <FacetRow
                                key={o[0]}
                                label={o[1]}
                                count={counts[i]}
                                held={o[0] == held}
                                at={i}
                                stop={i == stop}
                                onPick={lambda { onChange("All" if o[0] == held else o[0]) }}
                            />
                        }
                    }
                </div>
            }
        }
    </div>;
}
