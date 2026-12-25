impl EmptyFlowLine(busy: bool = False, onSeed: Callable[[], any] = None) -> JsxElement {
    return <div
        data-empty="flowline"
        className="surface mx-auto flex w-full max-w-md flex-col items-start gap-3 rounded-xl p-6"
    >
        <h2 className="text-section font-semibold">No flow line yet</h2>
        <p className="text-reading text-text-secondary">
            Flowline sets up the Software team flow line: seven steps from a new GitHub issue to Done, with a role on each.
        </p>
        <Button
            disabled={busy}
            onClick={lambda {
                if onSeed {
                    launch(onSeed());
                }
            }}
        >{"Setting up…" if busy else "Set up the flow line"}</Button>
    </div>;
}
