impl StepPick(
    stepKey: str,
    label: str,
    kind: str,
    color: str,
    count: int,
    peak: int,
    current: bool,
    ai: bool,
    onPick: Callable[[str], any],
) -> JsxElement {
    drawn = bool(document.querySelector('[data-step="' + stepKey + '"]'));
    return <DropdownMenuItem
        disabled={not drawn}
        aria-current={"location" if current else None}
        className={"min-h-11 gap-2 px-2 text-[13px]" + (" bg-bg-selected font-medium" if current else "")}
        onSelect={lambda { onPick(stepKey); }}
    >
        <StepIcon color={color} kind={kind} size={14} />
        <span className="min-w-0 flex-1 truncate">{label}</span>
        {
            if ai {
                <AiMark key="ai" />
            }
        }
        <span aria-hidden="true" className="line-load w-20 shrink-0">
            <span style={{"width": str(loadShare(count, peak)) + "%"}} />
        </span>
        <span className="num w-6 shrink-0 text-right text-text-secondary">{str(count)}</span>
    </DropdownMenuItem>;
}
