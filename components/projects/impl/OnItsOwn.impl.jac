impl OnItsOwn(
    projectId: str, on: bool, onChanged: Callable[[], any] = None
) -> JsxElement {
    has busy: bool = False;

    async def flip(wanted: bool) {
        busy = True;
        try {
            result = await (
                root spawn SetOnItsOwn(project_id=projectId, on_its_own=wanted)
            );
            if not result.reports {
                toast.error("Could not change that project");
            }
            forgetWorkspace();
            if onChanged {
                await onChanged();
            }
        } except Exception as e {
            toast.error("Could not change that project");
        }
        busy = False;
    }

    return <div
        className="grid grid-cols-[minmax(0,1fr)_auto] items-center gap-x-4 px-4 py-3"
        data-on-its-own={"on" if on else "off"}
    >
        <div>
            <label
                htmlFor="on-its-own"
                className="text-ui font-medium"
            >Runs on its own</label>
            <p className="mt-0.5 text-meta text-muted-foreground">
                Each agent's verdict moves the task to the next step. Nobody is asked: an ask is
                refused and the agent goes on, and a change is pushed with no hold. An approved
                change merges to the base branch: for test repositories.
            </p>
        </div>
        <Switch
            id="on-its-own"
            checked={on}
            disabled={busy}
            onCheckedChange={lambda (v: bool) { launch(flip(v)) }}
        />
    </div>;
}
