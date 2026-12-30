impl ProjectBasics(
    project: Project, repos: list[RepoView], onChanged: Callable[[], any]
) -> JsxElement {
    has editing: bool = False,
        busy: bool = False,
        fName: str = "",
        fDescription: str = "";

    async def save {
        busy = True;
        try {
            await (
                root spawn SaveProject(
                    project_id=jid(project),
                    name=fName.strip(),
                    description=fDescription,
                )
            );
            forgetWorkspace();
            editing = False;
            await onChanged();
        } except Exception as e {
            toast.error("Could not save that project");
        }
        busy = False;
    }
    return <SettingsGroup title="Project" group="project">
        <SettingRow label="Name" hint={project.description}>
            <div className="flex items-center gap-3">
                <span className="text-ui text-text-secondary">{project.name}</span>
                <Button
                    variant="outline"
                    size="sm"
                    onClick={lambda {
                        fName = project.name;
                        fDescription = project.description;
                        editing = True;
                    }}
                >Rename</Button>
            </div>
        </SettingRow>
        <ProjectArchive project={project} repos={repos} />
        <ProjectDialog
            open={editing}
            editing={True}
            name={fName}
            description={fDescription}
            saving={busy}
            onName={lambda (v: str) { fName = v; }}
            onDescription={lambda (v: str) { fDescription = v; }}
            onOpenChange={lambda (o: bool) { editing = o; }}
            onSave={save}
        />
    </SettingsGroup>;
}
