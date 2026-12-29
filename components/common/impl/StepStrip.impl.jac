impl underStrip(e: any) -> bool {
    strip: any = document.querySelector("[data-step-strip]");
    hit: any = e.target;
    if not strip or not hit.closest("main") or hit.closest(TAKEN) {
        return False;
    }
    box = strip.getBoundingClientRect();
    return box.width > 0 and e.clientY >= box.bottom and e.clientY < box.top + TAP;
}

impl StepStrip(
    keys: list[str],
    labels: list[str],
    kinds: list[str],
    colors: list[str],
    counts: list[int],
    peak: int,
    current: str,
    onPick: Callable[[str], any],
) -> JsxElement {
    has open: bool = False,
        goRef: Ref[str] = Ref("");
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

    useEffect(
        lambda -> any {
            w: any = window;
            onPress: any = lambda (e: any) {
                if underStrip(e) {
                    open = True;
                }
            };
            w.addEventListener("click", onPress);
            return lambda { w.removeEventListener("click", onPress); };
        },
        [],
    );

    return <DropdownMenu open={open} onOpenChange={lambda (o: bool) { open = o; }}>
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
                    >
                        <span
                            style={{"width": str(loadShare(counts[i], peak)) + "%"}}
                        />
                    </span>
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
                        onPick={lambda (picked: str) { goRef.current = picked; }}
                    />
                }
            }
        </DropdownMenuContent>
    </DropdownMenu>;
}
