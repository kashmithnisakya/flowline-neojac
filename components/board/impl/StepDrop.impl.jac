impl StepDrop(
    columnKey: str,
    label: str,
    folded: bool,
    onDropTask: Callable[[str, str], any],
    children: any = None,
) -> JsxElement {
    has dragOver: bool = False;

    def drop(e: DragEvent) {
        e.preventDefault();
        dragOver = False;
        dt = e.dataTransfer;
        if dt and dt.getData(DRAG_TYPE) {
            launch(onDropTask(dt.getData(DRAG_TYPE), columnKey));
        }
    }

    def leave(e: DragEvent) {
        ct: any = e.currentTarget;
        if not ct.contains(e.relatedTarget) {
            dragOver = False;
        }
    }

    return <section
        data-step={columnKey}
        data-fold={"true" if folded else "false"}
        aria-label={label}
        className={"group/step flex scroll-mt-[calc(var(--phone-bar)+var(--line-h))] flex-col transition-colors lg:scroll-mt-[calc(var(--line-h)+var(--heads-h))]" + (" bg-accent/50" if dragOver else "")}
        onDragOver={lambda (e: DragEvent) {
            e.preventDefault();
            dragOver = True;
        }}
        onDragLeave={leave}
        onDrop={drop}
    >{children}</section>;
}
