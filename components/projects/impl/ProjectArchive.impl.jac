impl archiveWords(repos: list[RepoView]) -> str {
    said = "It leaves the sidebar and the project pickers. Its tasks, log entries and "
        "repositories keep pointing at it.";
    importing = [r.full_name for r in repos if r.auto_sync];
    if len(importing) > 0 {
        return said
            + " Import new issues is on for "
            + ", ".join(importing)
            + ", so GitHub keeps adding issues to it until you turn that off.";
    }
    return said;
}

impl ProjectArchive(project: Project, repos: list[RepoView]) -> JsxElement {
    has asking: bool = False,
        busy: bool = False;

    async def archive {
        busy = True;
        try {
            await (root spawn ArchiveProject(project_id=jid(project)));
            forgetWorkspace();
            asking = False;
            toast.success("Project archived");
            navigate("/board");
        } except Exception as e {
            toast.error("Could not archive that project");
        }
        busy = False;
    }

    return <>
        <SettingRow
            label="Archive project"
            hint="Hides it from the sidebar. Its tasks stay."
        >
            <Button variant="outline" size="sm" onClick={lambda { asking = True; }}>
                Archive
            </Button>
        </SettingRow>
        <ConfirmDialog
            open={asking}
            title={"Archive " + project.name + "?"}
            body={archiveWords(repos)}
            confirmLabel="Archive project"
            busy={busy}
            onConfirm={archive}
            onOpenChange={lambda (o: bool) { asking = o; }}
        />
    </>;
}
