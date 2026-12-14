impl DeleteTaskDialog(
    open: bool,
    title: str,
    hasIssue: bool,
    busy: bool,
    onConfirm: Callable[[], any],
    onOpenChange: Callable[[bool], any],
) -> JsxElement {
    named = title.strip();
    lost = "Its notes and checklist are deleted with it, and it cannot be brought back.";
    if hasIssue {
        lost = lost
            + " Its GitHub issue stays as it is, and a repository that imports issues can add it "
                "again as a new task.";
    }
    return <ConfirmDialog
        open={open}
        title={("Delete “" + named + "”?") if named else "Delete this task?"}
        body={lost}
        confirmLabel="Delete task"
        busy={busy}
        onConfirm={onConfirm}
        onOpenChange={lambda (o: bool) {
            if not busy {
                onOpenChange(o);
            }
        }}
    />;
}
