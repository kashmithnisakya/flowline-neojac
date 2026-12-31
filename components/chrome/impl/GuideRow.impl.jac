impl GuideRow(item: GuideItem, next: bool) -> JsxElement {
    tone = "text-text-tertiary line-through"
        if item.done
        else ("font-medium text-text-primary" if next else "text-text-secondary");
    return <li
        data-guide-item={item.key}
        data-done={"true" if item.done else "false"}
        className="flex min-h-6 items-center gap-2 text-ui"
    >
        <Tick done={item.done} />
        <span className={"min-w-0 truncate " + tone}>{item.label}</span>
        <span className="sr-only">{", done" if item.done else ""}</span>
    </li>;
}
