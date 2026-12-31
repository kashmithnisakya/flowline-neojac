impl ChecklistEditor(
    taskId: str, items: list[dict[str, any]], onChange: Callable[[TaskView], any] = None
) -> JsxElement {
    has rows: list[dict[str, any]] = items,
        busy: bool = False;
    def absorb(result: any) {
        view: TaskView | None = result.reports[0] if result.reports else None;
        if view {
            rows = [
                {"id": c.id, "text": c.text, "done": c.done}
                for c in view.checklist
            ];
            if onChange {
                launch(onChange(view));
            }
        }
    }

    async def add(text: str) {
        if busy {
            return;
        }
        busy = True;
        try {
            absorb(await (root spawn AddChecklistItem(task_id=taskId, text=text)));
        } except Exception as e {
            toast.error("Could not update the checklist");
        }
        busy = False;
    }

    async def setItem(itemId: str, done: str, text: str) {
        busy = True;
        try {
            absorb(
                await (
                    root spawn SetChecklistItem(
                        task_id=taskId, item_id=itemId, done=done, text=text
                    )
                ),
            );
        } except Exception as e {
            toast.error("Could not update the checklist");
        }
        busy = False;
    }

    async def removeItem(itemId: str) {
        busy = True;
        try {
            absorb(
                await (root spawn RemoveChecklistItem(task_id=taskId, item_id=itemId))
            );
        } except Exception as e {
            toast.error("Could not update the checklist");
        }
        busy = False;
    }
    total = len(rows);
    ticked = 0;
    for item in rows {
        if item["done"] {
            ticked = ticked + 1;
        }
    }
    return <section className="grid" aria-label="Checklist">
        <div className="flex min-h-8 items-center justify-between gap-3">
            <h3 className="text-ui font-semibold">Checklist</h3>
            {
                if total > 0 {
                    <span key="count" className="num text-meta text-muted-foreground">
                        {str(ticked) + " of " + str(total)}
                    </span>
                }
            }
        </div>
        {
            if total > 0 {
                <ul key="rows">
                    {
                        for item in rows {
                            <ChecklistRow
                                key={item["id"]}
                                item={item}
                                busy={busy}
                                onSet={setItem}
                                onRemove={removeItem}
                            />
                        }
                    }
                </ul>
            }
        }
        <ChecklistAdd full={total >= 50} busy={busy} onAdd={add} />
    </section>;
}
