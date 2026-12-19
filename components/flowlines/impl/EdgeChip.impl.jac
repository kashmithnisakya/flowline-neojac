impl EdgeChip(
    text: str,
    left: float,
    top: float,
    width: float,
    wire: str = "",
    route: str = "",
    label: str = "",
    carries: str = "",
    moves: str = "",
    lit: bool = False,
    dim: bool = False,
    editing: bool = False,
    onPick: Callable[[], any] = None,
) -> JsxElement {
    has shown: bool = False;
    box = {
        "left": str(left) + "px",
        "top": str(top) + "px",
        "width": str(width) + "px",
        "height": str(CHIP_H) + "px",
    };
    look = CHIP_LOOK
        + (
            " border-border-strong text-foreground"
                if lit
                else " border-border text-muted-foreground"
        )
        + (" opacity-30" if dim else "");
    if editing {
        return <button
            type="button"
            tabIndex={0}
            data-chip="label"
            data-for={wire}
            aria-label={"Edit the arrow from " + route}
            className={look + CHIP_FOCUS}
            style={box}
            onClick={lambda (e: MouseEvent) {
                e.stopPropagation();
                if onPick {
                    launch(onPick());
                }
            }}
        >{text}</button>;
    }
    if not carries and not moves {
        return <span
            data-chip="label"
            data-for={wire}
            className={look + " pointer-events-none"}
            style={box}
        >{text}</span>;
    }
    return <Popover open={shown} onOpenChange={lambda (v: bool) { shown = v; }}>
        <PopoverTrigger
            type="button"
            tabIndex={0}
            data-chip="label"
            data-for={wire}
            data-more="yes"
            aria-label={text + ", the arrow from " + route}
            className={look + CHIP_FOCUS}
            style={box}
            onClick={lambda (e: MouseEvent) {
                e.stopPropagation();
                e.preventDefault();
                shown = True;
            }}
            onPointerEnter={lambda (e: any) {
                if e.pointerType == "mouse" {
                    shown = True;
                }
            }}
            onPointerLeave={lambda (e: any) {
                if e.pointerType == "mouse" {
                    shown = False;
                }
            }}
            onFocus={lambda (e: any) {
                if e.target.matches(":focus-visible") {
                    shown = True;
                }
            }}
            onBlur={lambda { shown = False; }}
        >{text}</PopoverTrigger>
        <PopoverContent
            side="top"
            sideOffset={6}
            collisionPadding={12}
            data-card="arrow"
            className="w-auto max-w-64 gap-1.5 p-3"
            onOpenAutoFocus={lambda (e: any) { e.preventDefault(); }}
            onCloseAutoFocus={lambda (e: any) { e.preventDefault(); }}
            onClick={lambda (e: MouseEvent) { e.stopPropagation(); }}
        ><EdgeFacts route={route} label={label} carries={carries} moves={moves} /></PopoverContent>
    </Popover>;
}
