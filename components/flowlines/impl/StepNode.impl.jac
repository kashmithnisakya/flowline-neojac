impl StepNode(
    step: StepView,
    rect: list[float],
    detail: str,
    titles: list[str],
    showTitles: bool = False,
    showOwner: bool = True,
    selected: bool = False,
    dim: bool = False,
    onSelect: Callable[[str], any] = None,
) -> JsxElement {
    hover = "" if selected else " cursor-pointer hover:border-foreground";
    return <div
        data-step={step.id}
        className={"absolute transition-opacity duration-150 " + ("z-20" if selected else "z-10") + (" opacity-40" if dim else "")}
        style={{"left": str(rect[0]) + "px", "top": str(rect[1]) + "px", "width": str(rect[2]) + "px", "height": str(rect[3]) + "px"}}
    >
        <button
            type="button"
            title={step.name + (", " + step.blurb if step.blurb else "")}
            className={"group relative flex h-full w-full items-start gap-2 rounded-xl border bg-card px-3 py-[7px] text-left transition-[border-color,box-shadow] duration-150 " + ("border-foreground ring-1 ring-foreground" if selected else "border-border-strong") + hover}
            onClick={lambda (e: MouseEvent) {
                e.stopPropagation();
                if onSelect {
                    launch(onSelect(step.id));
                }
            }}
        >
            <span className="flex h-5 shrink-0 items-center">
                <StepIcon color={colorKey(step.color)} kind={step.kind} />
            </span>
            <span className="flex min-w-0 flex-1 flex-col overflow-hidden">
                <span className="truncate text-ui leading-5 font-semibold">{step.name}</span>
                {
                    if detail != "low" {
                        <NodeMeta key="meta" step={step} showOwner={showOwner} />
                    }
                }
                {
                    if showTitles {
                        <NodeTitles
                            key="titles"
                            titles={titles}
                            more={step.task_count - len(titles)}
                        />
                    }
                }
            </span>
        </button>
        {
            if len(step.ai) > 0 {
                <StepAiChip key="ai" names={step.ai} compact={detail == "low"} />
            }
        }
    </div>;
}
