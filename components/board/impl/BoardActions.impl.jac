impl BoardActions(
    ghConnected: bool,
    syncing: bool,
    syncNote: str,
    busy: bool,
    onSync: Callable[[], any],
    onNew: Callable[[], any],
    filtersShown: bool,
    filtersOn: int,
    onFilters: Callable[[], any] | None,
) -> JsxElement {
    syncLabel = (syncNote or "Syncing…") if syncing else "Sync GitHub";
    return <>
        {
            if ghConnected {
                <Button
                    key="sync"
                    variant="ghost"
                    className="max-md:hidden"
                    disabled={syncing}
                    onClick={onSync}
                >
                    {
                        if syncing {
                            <Spinner key="sp" />
                        }
                    }
                    <span>{syncLabel}</span>
                </Button>
            }
        }
        {
            if ghConnected {
                <button
                    key="syncicon"
                    type="button"
                    aria-label={syncLabel}
                    disabled={syncing}
                    className={ICON_BUTTON}
                    onClick={onSync}
                >
                    {<Spinner /> if syncing else <PageIcon name="sync" size={18} />}
                </button>
            }
        }
        {
            if onFilters {
                <button
                    key="filters"
                    type="button"
                    data-filters-toggle="true"
                    aria-label={"Search and filters" + (", " + str(filtersOn) + " on" if filtersOn > 0 else "")}
                    aria-expanded={filtersShown}
                    className={ICON_BUTTON + (" bg-bg-selected text-text-primary" if filtersShown else "")}
                    onClick={onFilters}
                >
                    <PageIcon name="filter" size={18} />
                    {
                        if filtersOn > 0 {
                            <span
                                key="n"
                                className="num absolute top-1 right-1 min-w-4 rounded-sm bg-text-primary px-1 text-center text-meta leading-4 font-medium text-bg-canvas"
                            >{str(filtersOn)}</span>
                        }
                    }
                </button>
            }
        }
        <Button
            className="max-lg:hidden"
            title={keyHint("New task", "N")}
            disabled={busy}
            onClick={onNew}
        >
                New task
                <span
                aria-hidden="true"
                className="kbd kbd-on-accent ml-0.5 max-md:hidden"
            >
                    N
                </span></Button>
    </>;
}
