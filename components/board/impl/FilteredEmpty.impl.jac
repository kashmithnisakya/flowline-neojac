impl FilteredEmpty(hidden: int, onClear: Callable[[], any]) -> JsxElement {
    return <div
        className="flex flex-col items-center gap-3 rounded-md border border-border-subtle px-6 py-12 text-center"
    >
        <p className="text-ui font-medium">No tasks match these filters</p>
        {
            if hidden > 0 {
                <p key="n" className="text-ui text-text-secondary">
                    {str(hidden)
                        + (" task is hidden" if hidden == 1 else " tasks are hidden")}
                </p>
            }
        }
        <Button variant="secondary" className="mt-1" onClick={onClear}>
                Clear filters
            </Button>
    </div>;
}
