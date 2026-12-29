impl optionLabel(options: list[list[str]], value: str) -> str {
    for o in options {
        if o[0] == value {
            return o[1];
        }
    }
    return value;
}

impl FilterMenu(
    facets: list[dict[str, any]],
    picked: int,
    anything: bool,
    countLabel: str,
    open: bool,
    onOpenChange: Callable[[bool], any],
    onClear: Callable[[], any],
) -> JsxElement {
    typed = "priority:high due:overdue";
    for f in facets {
        if f["key"] == "role" and len(f["options"]) > 0 {
            typed = "role:"
                + str(f["options"][0][1]).split(" ")[0].lower()
                + " due:overdue";
        }
    }
    return <Popover open={open} onOpenChange={onOpenChange}>
        <PopoverTrigger
            className="toolbar-filter"
            data-active={"true" if picked > 0 else "false"}
        ><svg
                width={14}
                height={14}
                viewBox="0 0 16 16"
                aria-hidden="true"
                fill="none"
                stroke="currentColor"
                strokeWidth={1.5}
                strokeLinecap="round"
            ><path d="M2.5 4.5h11M4.5 8h7M6.5 11.5h3" /></svg>
                Filter
                {
                if picked > 0 {
                    <span key="n" className="num text-text-tertiary">
                        {str(picked)}
                    </span>
                }
            }</PopoverTrigger>
        <PopoverContent
            align="start"
            collisionPadding={16}
            aria-label="Filter tasks"
            data-filter-panel="true"
            className="w-auto max-w-[calc(100vw-2rem)] gap-3 p-3"
        >
            <FilterPanel facets={facets} />
            <div className="flex items-center gap-3 border-t border-border pt-3">
                <p className="min-w-0 flex-1 truncate text-meta text-text-secondary">
                    Or type it in search:
                    <span className="font-mono">{" " + typed}</span></p>
                <span
                    data-panel-count="true"
                    className="num text-meta whitespace-nowrap text-text-secondary"
                >{countLabel}</span>
                <button
                    type="button"
                    tabIndex={0}
                    className="toolbar-filter aria-disabled:cursor-default aria-disabled:opacity-50 aria-disabled:hover:bg-transparent aria-disabled:hover:text-muted-foreground"
                    aria-disabled={not anything}
                    onClick={lambda {
                        if anything {
                            launch(onClear());
                        }
                    }}
                >
                        Clear filters
                    </button>
            </div>
        </PopoverContent>
    </Popover>;
}
