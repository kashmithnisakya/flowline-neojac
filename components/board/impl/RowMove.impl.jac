impl Arrow -> JsxElement {
    return <svg width={14} height={14} viewBox="0 0 16 16" aria-hidden="true">
        <path
            d="M3 8h9.5M9 4.5 12.5 8 9 11.5"
            fill="none"
            stroke="currentColor"
            strokeWidth={1.6}
            strokeLinecap="round"
            strokeLinejoin="round"
        />
    </svg>;
}

impl RowMove(
    task: TaskRow,
    open: bool,
    onOpenChange: Callable[[bool], any],
    columnKey: str,
    route: dict[str, any],
    onMove: Callable[[TaskRow, str], any],
) -> JsxElement {
    has fromArrow: bool = False;

    name = "Move " + task.title;

    def refocus {
        spot = ('[data-task-row="' + task.id + '"] .row-move')
            if fromArrow
            else ('[data-task-open="' + task.id + '"]');
        fromArrow = False;
        window.setTimeout(
            lambda {
                el: any = document.querySelector(spot);
                if el {
                    el.focus({"preventScroll": True});
                }
            },
            0,
        );
    }

    if open {
        return <MoveMenu
            open={True}
            onOpenChange={onOpenChange}
            current={columnKey}
            keys={route["keys"]}
            labels={route["labels"]}
            colors={route["colors"]}
            steps={route["steps"]}
            onPick={lambda (k: str) { onMove(task, k) }}
            triggerClass={TRIGGER}
            triggerLabel={name}
            align="end"
            onClosed={refocus}
        />;
    }
    return <button
        type="button"
        tabIndex={0}
        aria-haspopup="menu"
        aria-expanded="false"
        aria-label={name}
        title={keyHint("Move to another step", "M")}
        className={TRIGGER}
        onClick={lambda (e: MouseEvent) {
            e.stopPropagation();
            fromArrow = True;
            launch(onOpenChange(True));
        }}
    ><Arrow /></button>;
}
