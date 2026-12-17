impl foldNote(done: bool, hidden: bool, filtered: bool, droppable: bool) -> str {
    if done and hidden {
        return " tasks are hidden.";
    }
    if filtered {
        return " has no matching task.";
    }
    if not droppable {
        return " is empty.";
    }
    if done {
        return " is empty. Drop a task here.";
    }
    return " is empty. Drop a task here, or press + to add one.";
}

impl EmptyStep(
    label: str, color: str, kind: str, note: str, onAdd: Callable[[], any] | None = None
) -> JsxElement {
    return <div
        className="flex h-[30px] items-center gap-2 pr-1 pl-2 text-[13px] text-text-tertiary max-lg:h-11"
    >
        <span aria-hidden="true" className="w-3.5 shrink-0" />
        <StepIcon color={color} kind={kind} size={14} />
        <p className="min-w-0 truncate">
            <span className="font-medium text-text-secondary">{label}</span>
            {note}
        </p>
        {
            if onAdd {
                <StepAdd key="add" label={label} onAdd={onAdd} shown={True} />
            }
        }
    </div>;
}
