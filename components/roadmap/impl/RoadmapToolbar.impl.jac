impl RoadmapToolbar(
    rangeLabel: str,
    size: str,
    onSize: Callable[[str], any],
    onEarlier: Callable[[], any],
    onToday: Callable[[], any],
    onLater: Callable[[], any],
    summary: str = "",
    undated: int = 0,
    busy: bool = False,
) -> JsxElement {
    undatedText = "1 task has no dates"
        if undated == 1
        else str(undated) + " tasks have no dates";
    return <div className="toolbar max-lg:pt-2">
        <div className="flex items-center gap-1" role="group" aria-label="Weeks shown">
            <Button
                variant="outline"
                size="sm"
                className="h-7"
                onClick={lambda { onToday() }}
            >
                    Today
                </Button>
            <Button
                variant="ghost"
                size="icon-sm"
                className="size-7 max-lg:w-11"
                aria-label="Earlier weeks"
                onClick={lambda { onEarlier() }}
            ><Chevron facing="left" /></Button>
            <Button
                variant="ghost"
                size="icon-sm"
                className="size-7 max-lg:w-11"
                aria-label="Later weeks"
                onClick={lambda { onLater() }}
            ><Chevron facing="right" /></Button>
        </div>
        <Segmented
            label="How many weeks"
            options={SIZES}
            value={size}
            onChange={onSize}
        />
        <span className="meta num max-lg:sr-only" aria-live="polite">{rangeLabel}</span>
        <Busy active={busy} />
        <div className="ml-auto flex flex-wrap items-center gap-x-3 gap-y-1">
            {
                if summary {
                    <span key="sum" className="meta num">{summary}</span>
                }
            }
            {
                if undated > 0 {
                    <Link
                        key="undated"
                        to="/board"
                        title="Dates are set in the task sheet on the board"
                        className="meta max-lg:flex max-lg:h-[30px] max-lg:items-center underline decoration-border-strong underline-offset-[3px] hover:text-text-primary"
                    >{undatedText}</Link>
                }
            }
        </div>
    </div>;
}
