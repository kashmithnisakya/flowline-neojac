impl Station(
    step: StepView, rect: list[float], selected: bool = False, onSelect: Callable[[str], any] = None
) -> JsxElement {
    said = step.name + ", " + ownerWord(step.owner) + ", " + nodeCount(step);
    return <div
        data-step={step.id}
        className={"absolute " + ("z-20" if selected else "z-10")}
        style={{"left": str(rect[0]) + "px", "top": str(rect[1]) + "px", "width": str(rect[2]) + "px"}}
    >
        <button
            type="button"
            aria-label={said}
            aria-pressed={selected}
            className="group flex w-full cursor-pointer flex-col items-center rounded-md outline-none focus-visible:ring-2 focus-visible:ring-ring"
            onClick={lambda (e: MouseEvent) {
                e.stopPropagation();
                if onSelect {
                    launch(onSelect(step.id));
                }
            }}
        >
            <StationMark kind={step.kind} color={colorKey(step.color)} selected={selected} />
            <span data-name="" className="text-ui leading-5 font-semibold whitespace-nowrap">
                {step.name}
            </span>
            <span className="num text-meta leading-[18px] whitespace-nowrap text-text-tertiary">
                {stationMeta(step)}
            </span>
        </button>
        {
            if len(step.ai) > 0 {
                <StepAiChip key="ai" names={step.ai} centred={True} />
            }
        }
    </div>;
}
