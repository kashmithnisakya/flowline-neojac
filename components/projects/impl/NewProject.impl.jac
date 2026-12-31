impl NewProject(
    open: bool, onOpenChange: Callable[[bool], any], onCreated: Callable[[str], any]
) -> JsxElement {
    has fName: str = "",
        fDescription: str = "",
        fRepoDraft: str = "",
        saving: bool = False;

    can with [open] entry {
        if open {
            fName = "";
            fDescription = "";
            fRepoDraft = "";
        }
    }

    async def create {
        named = fName.strip();
        if not named or saving {
            return;
        }
        saving = True;
        try {
            result = await (
                root spawn SaveProject(
                    project_id="", name=named, description=fDescription
                )
            );
            saved = result.reports[0] if result.reports else None;
            if not saved {
                toast.error("Could not save that project");
                saving = False;
                return;
            }
            made = jid(saved);
            draft = normalizeRepoInput(fRepoDraft);
            if fRepoDraft.strip() and draft {
                await (root spawn AddRepo(full_name=draft, project_id=made));
            } elif fRepoDraft.strip() {
                toast.error("That did not look like a GitHub repository");
            }
            forgetWorkspace();
            await loadWorkspace();
            saving = False;
            toast.success("Project created");
            launch(onCreated(made));
        } except Exception as e {
            toast.error("Could not save that project");
            saving = False;
        }
    }

    return <ProjectDialog
        open={open}
        editing={False}
        name={fName}
        description={fDescription}
        saving={saving}
        onName={lambda (v: str) { fName = v; }}
        onDescription={lambda (v: str) { fDescription = v; }}
        onOpenChange={lambda (o: bool) { launch(onOpenChange(o)); }}
        onSave={lambda { launch(create()); }}
        repoDraft={fRepoDraft}
        onRepoDraft={lambda (v: str) { fRepoDraft = v; }}
    />;
}
