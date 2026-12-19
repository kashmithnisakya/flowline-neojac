impl FacetRow(
    label: str, count: int, held: bool, at: int, stop: bool, onPick: Callable[[], any]
) -> JsxElement {
    return <button
        type="button"
        role="option"
        aria-selected={held}
        data-at={str(at)}
        tabIndex={0 if stop else -1}
        className={"flex w-full items-center gap-2 rounded-md px-2 text-[13px] hover:bg-bg-hover focus-visible:-outline-offset-2 lg:min-h-7 " + ("bg-bg-selected font-medium" if held else "")}
        onClick={lambda { onPick() }}
    >
        <span className="min-w-0 flex-1 truncate text-left" title={label}>{label}</span>
        {
            if held {
                <svg
                    key="held"
                    width={14}
                    height={14}
                    viewBox="0 0 16 16"
                    aria-hidden="true"
                    fill="none"
                    stroke="currentColor"
                    strokeWidth={1.75}
                    strokeLinecap="round"
                    strokeLinejoin="round"
                    className="shrink-0"
                ><path d="m3.5 8.5 3 3 6-7" /></svg>
            }
        }
        <span
            data-facet-count="true"
            className="num min-w-6 shrink-0 text-right text-xs text-text-secondary"
        >{str(count)}</span>
        <span className="sr-only">{" task" if count == 1 else " tasks"}</span>
    </button>;
}
