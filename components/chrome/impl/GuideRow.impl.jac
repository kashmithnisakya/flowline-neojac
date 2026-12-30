impl GuideRow(item: GuideItem, next: bool) -> JsxElement {
    tone = "text-text-tertiary line-through"
        if item.done
        else ("font-medium text-text-primary" if next else "text-text-secondary");
    return <li
        data-guide-item={item.key}
        data-done={"true" if item.done else "false"}
        className="flex min-h-6 items-center gap-2 text-ui"
    >
        <span
            aria-hidden="true"
            className={"grid size-3.5 shrink-0 place-items-center rounded-full " + ("bg-text-tertiary text-bg-elevated" if item.done else "border border-border-strong")}
        >
            {
                if item.done {
                    <svg key="tick" viewBox="0 0 12 12" className="size-2.5">
                        <polyline
                            points="2.5 6.5 5 9 9.5 3.5"
                            fill="none"
                            stroke="currentColor"
                            strokeWidth="1.8"
                        />
                    </svg>
                }
            }
        </span>
        <span className={"min-w-0 truncate " + tone}>{item.label}</span>
        <span className="sr-only">{", done" if item.done else ""}</span>
    </li>;
}
