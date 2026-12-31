impl CommandsHead(
    agent: AgentView,
    places: list[str],
    editing: bool,
    dirty: bool,
    saving: bool,
    onEdit: Callable[[], any],
    onLeave: Callable[[], any],
    onSave: Callable[[], any],
) -> JsxElement {
    rest = "Any other command is refused: nobody answers a run there.";
    if agent.runner == "codex" {
        rest = "Codex asks for nothing, so on Codex every command runs.";
    } elif answeredOn(places) {
        rest = "Any other command waits for a person's yes, and is refused on a "
            "project that runs "
            + "on its own.";
    }
    return <div className="flex flex-wrap items-start gap-x-4 gap-y-2">
        <div className="min-w-0 flex-1 basis-64">
            <h3
                id="commands-title"
                className="text-ui font-medium"
            >Allowed commands</h3>
            <p className="meta">
                {"Its runs on "
                    + placesText(places)
                    + " may run these without asking, such as the tests. "
                    + rest}
            </p>
        </div>
        <div className="flex shrink-0 items-center gap-2">
            {
                if not editing {
                    <Button
                        key="edit"
                        id="commands-edit"
                        variant="outline"
                        onClick={lambda { onEdit(); }}
                    >Edit commands</Button>
                }
            }
            {
                if editing {
                    <Button
                        key="leave"
                        variant="ghost"
                        onClick={lambda {
                            if not saving {
                                onLeave();
                            }
                        }}
                    >{"Discard" if dirty else "Done"}</Button>
                }
            }
            {
                if dirty {
                    <Button
                        key="save"
                        aria-disabled={saving}
                        onClick={lambda { onSave(); }}
                    >{"Saving…" if saving else "Save"}</Button>
                }
            }
        </div>
    </div>;
}
