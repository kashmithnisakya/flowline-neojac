impl FilterSheet(
    open: bool,
    facets: list[dict[str, any]],
    hideDone: bool,
    doneLabel: str,
    countLabel: str,
    anything: bool,
    onOpenChange: Callable[[bool], any],
    onHideDone: Callable[[], any],
    onClear: Callable[[], any],
) -> JsxElement {
    return <Sheet open={open} onOpenChange={onOpenChange}>
        <SheetContent
            side="bottom"
            data-filter-panel="true"
            className="flex max-h-[85dvh] flex-col gap-0 rounded-t-xl p-0"
        >
            <SheetHeader className="border-b px-4 py-3">
                <SheetTitle className="text-section font-semibold">Filters</SheetTitle>
            </SheetHeader>
            <div className="min-h-0 flex-1 overflow-y-auto px-2 py-4">
                <FilterPanel facets={facets} narrow={True}>
                    <label className="flex min-h-11 items-center gap-2 px-2 text-ui">
                        <Checkbox
                            checked={not hideDone}
                            onCheckedChange={lambda { onHideDone() }}
                        />
                        {doneLabel}
                    </label>
                </FilterPanel>
            </div>
            <div
                className="flex items-center gap-2 border-t px-4 py-3 pb-[calc(0.75rem+env(safe-area-inset-bottom))]"
            >
                <span
                    data-panel-count="true"
                    className="num text-meta text-muted-foreground"
                >{countLabel}</span>
                <Button
                    variant="ghost"
                    className="ml-auto h-11 aria-disabled:opacity-50"
                    aria-disabled={not anything}
                    onClick={lambda {
                        if anything {
                            launch(onClear());
                        }
                    }}
                >
                    Clear filters
                </Button>
                <Button className="h-11" onClick={lambda { onOpenChange(False) }}>
                    Show tasks
                </Button>
            </div>
        </SheetContent>
    </Sheet>;
}
