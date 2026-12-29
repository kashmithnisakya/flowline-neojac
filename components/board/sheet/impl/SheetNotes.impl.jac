impl SheetNotes(
    notes: str,
    hasNotes: bool,
    editing: bool,
    shown: bool,
    failed: bool,
    onEdit: Callable[[bool], any],
    onChange: Callable[[str], any],
    onRetry: Callable[[], any],
) -> JsxElement {
    def startWriting(e: any) {
        hit: any = e.target;
        if hit and hit.closest("a") {
            return;
        }
        launch(onEdit(True));
    }
    def startField(e: any) {
        field: any = e.target;
        end = len(str(field.value or ""));
        field.setSelectionRange(end, end);
        if not editing {
            launch(onEdit(True));
        }
    }
    def stopWriting {
        if notes and notes.strip() {
            launch(onEdit(False));
        }
    }
    return <section className="grid" aria-label="Notes">
        {
            if not shown {
                if failed {
                    <div
                        key="failed"
                        className="flex items-center justify-between gap-2 rounded-md border border-destructive/30 px-2 py-2 text-ui text-destructive"
                    >
                        <span>Notes and checklist could not be loaded.</span>
                        <Button
                            variant="ghost"
                            size="xs"
                            onClick={lambda { onRetry() }}
                        >
                            Try again
                        </Button>
                    </div>
                } else {
                    <div key="loading" className="grid gap-2 py-1" aria-busy="true">
                        <Skeleton className="h-3.5 w-4/5" />
                        <Skeleton className="h-3.5 w-3/5" />
                    </div>
                }
            } elif editing or not hasNotes {
                <GrowText
                    key="write"
                    aria-label="Notes"
                    data-notes-field="true"
                    className="min-h-8 max-lg:min-h-11 py-1 text-ui leading-5 text-foreground"
                    placeholder="Write here. Markdown works."
                    value={notes}
                    autoFocus={editing}
                    onFocus={startField}
                    onChange={lambda (e: any) { launch(onChange(e.target.value)); }}
                    onBlur={stopWriting}
                />
            } else {
                <div
                    key="read"
                    role="textbox"
                    aria-multiline="true"
                    aria-label="Notes"
                    tabIndex={0}
                    data-notes-view="true"
                    className="min-h-8 max-lg:min-h-11 cursor-text py-1 text-ui leading-5 text-foreground outline-none"
                    onClick={startWriting}
                    onFocus={lambda (e: any) {
                        if e.target == e.currentTarget {
                            startWriting(e);
                        }
                    }}
                ><Markdown text={notes} /></div>
            }
        }
    </section>;
}
