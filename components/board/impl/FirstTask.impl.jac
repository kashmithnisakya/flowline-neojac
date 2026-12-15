impl FirstTask(project: str, step: str, onAdd: Callable[[], any]) -> JsxElement {
    return <div
        data-first-task="true"
        className="flex flex-wrap items-center justify-between gap-x-6 gap-y-3 rounded-md border border-border-subtle px-4 py-3"
    >
        <div className="flex min-w-0 flex-col gap-0.5">
            <p className="text-[13px] font-medium">
                {"No tasks in " + (project or "this project") + " yet"}
            </p>
            <p className="text-[13px] text-text-secondary">
                {"The first one starts in " + step + "."}
            </p>
        </div>
        <Button variant="secondary" onClick={lambda { onAdd() }}>
                Add the first task
            </Button>
    </div>;
}
