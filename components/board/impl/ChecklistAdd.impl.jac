impl ChecklistAdd(full: bool, busy: bool, onAdd: Callable[[str], any]) -> JsxElement {
    has writing: bool = False,
        draft: str = "";
    async def commit {
        text = draft.strip();
        if not text or busy {
            return;
        }
        draft = "";
        await onAdd(text);
    }
    def onKey(e: KeyboardEvent) {
        if e.key == "Enter" and not getattr(e.nativeEvent, "isComposing", False) {
            e.preventDefault();
            launch(commit());
        } elif e.key == "Escape" {
            draft = "";
            writing = False;
        }
    }
    if full {
        return <p className="flex min-h-8 items-center text-ui text-text-tertiary">
            The checklist is full (50 items).
        </p>;
    }
    if not writing {
        return <button
            type="button"
            tabIndex={0}
            data-checklist-add="true"
            className="flex h-8 max-lg:min-h-11 w-full items-center gap-3 rounded-md text-left text-ui text-text-tertiary hover:text-foreground"
            onClick={lambda { writing = True; }}
        ><span aria-hidden="true" className="w-4 text-center">+</span>
            Add item
        </button>;
    }
    return <div className="flex min-h-8 max-lg:min-h-11 items-center gap-3">
        <span
            aria-hidden="true"
            className="size-4 flex-none rounded-[4px] border border-input dark:bg-input/30"
        />
        <input
            data-checklist-new="true"
            aria-label="New checklist item"
            placeholder="Add item"
            autoFocus={True}
            value={draft}
            className="h-8 max-lg:min-h-11 min-w-0 flex-1 bg-transparent text-ui outline-none placeholder:text-text-tertiary"
            onChange={lambda (e: any) { draft = e.target.value; }}
            onKeyDown={onKey}
            onBlur={lambda {
                if not draft.strip() {
                    writing = False;
                }
            }}
        />
    </div>;
}
