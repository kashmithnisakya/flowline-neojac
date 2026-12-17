impl StepStrip(
    keys: list[str],
    labels: list[str],
    kinds: list[str],
    colors: list[str],
    counts: list[int],
    ai: list[bool],
    peak: int,
    current: str,
    onPick: Callable[[str], any],
) -> JsxElement {
    has goRef: Ref[str] = Ref("");
    nowAt = "";
    for (i, key) in enumerate(keys) {
        if key == current {
            nowAt = labels[i];
        }
    }

    def closed {
        goal = goRef.current;
        goRef.current = "";
        if goal {
            w: any = window;
            w.setTimeout(lambda { onPick(goal); }, 0);
        }
    }

    return <DropdownMenu>
        <DropdownMenuTrigger
            data-step-strip="true"
            className="step-strip lg:hidden"
            aria-label={"Go to a step" + (", now at " + nowAt if nowAt else "")}
        >
            {
                for (i, key) in enumerate(keys) {
                    <span
                        key={key}
                        data-strip-step={key}
                        data-current={"true" if key == current else "false"}
                    ><span style={{"width": str(loadShare(counts[i], peak)) + "%"}} /></span>
                }
            }
        </DropdownMenuTrigger>
        <DropdownMenuContent
            align="center"
            sideOffset={2}
            collisionPadding={16}
            className="max-w-md"
            onCloseAutoFocus={closed}
        >
            {
                for (i, key) in enumerate(keys) {
                    <StepPick
                        key={key}
                        stepKey={key}
                        label={labels[i]}
                        kind={kinds[i]}
                        color={colors[i]}
                        count={counts[i]}
                        peak={peak}
                        current={key == current}
                        ai={i < len(ai) and ai[i]}
                        onPick={lambda (picked: str) { goRef.current = picked; }}
                    />
                }
            }
        </DropdownMenuContent>
    </DropdownMenu>;
}
