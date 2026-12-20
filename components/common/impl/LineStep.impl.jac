impl loadShare(count: int, peak: int) -> float {
    if count <= 0 or peak <= 0 {
        return 0.0;
    }
    part = count * 100.0 / peak;
    return LOAD_FLOOR if part < LOAD_FLOOR else part;
}

impl LineStep(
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
    share = loadShare(count, peak);
    tone = "hover:bg-bg-hover";
    if current {
        tone = "bg-bg-selected";
    } elif count == 0 {
        tone = "text-text-tertiary hover:bg-bg-hover hover:text-text-primary";
    }
    return <li data-line-step={stepKey} className="line-tab">
        <button
            type="button"
            aria-current={"location" if current else None}
            onClick={lambda { onPick(stepKey) }}
            className={"flex h-7 items-center gap-2 self-start rounded-md px-2 text-ui font-medium whitespace-nowrap outline-none transition-colors focus-visible:ring-2 focus-visible:ring-ring focus-visible:ring-inset " + tone}
        >
            <StepIcon color={color} kind={kind} size={14} />
            {label}
            <span key={"n" + str(count)} className="num count-in font-normal text-text-tertiary">
                {str(count)}
            </span>
            {
                if ai {
                    <span key="ai" className="flex" title="An AI agent runs on this step">
                        <AiMark />
                    </span>
                }
            }
        </button>
        <span aria-hidden="true" className="line-load">
            <span data-load={str(Math.round(share))} style={{"width": str(share) + "%"}} />
        </span>
    </li>;
}
