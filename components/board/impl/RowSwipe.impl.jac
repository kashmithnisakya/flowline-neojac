impl RowSwipe(
    width: float, onMove: Callable[[], any], onDone: Callable[[], any] | None
) -> JsxElement {
    act = "flex h-full w-18 shrink-0 items-center justify-center text-ui font-medium "
        "text-bg-canvas";
    return <span
        data-swipe-acts="true"
        className="absolute inset-y-0 right-0 flex justify-end overflow-hidden rounded-r-md"
        style={{"width": str(width) + "px"}}
    >
        <button
            type="button"
            tabIndex={-1}
            className={act + " bg-text-secondary"}
            onClick={lambda (e: MouseEvent) {
                e.stopPropagation();
                launch(onMove());
            }}
        >Move</button>
        {
            if onDone {
                <button
                    key="done"
                    type="button"
                    tabIndex={-1}
                    className={act + " bg-success"}
                    onClick={lambda (e: MouseEvent) {
                        e.stopPropagation();
                        launch(onDone());
                    }}
                >Done</button>
            }
        }
    </span>;
}
