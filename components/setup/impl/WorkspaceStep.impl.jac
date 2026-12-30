impl WorkspaceStep(
    orgName: str,
    projectName: str,
    orgError: str,
    projectError: str,
    saveError: str,
    busy: bool,
    onOrg: Callable[[str], any],
    onProject: Callable[[str], any],
    onSubmit: Callable[[any], any],
) -> JsxElement {
    return <form onSubmit={onSubmit} noValidate={True} className="flex flex-col gap-6">
        <StepTitle
            title="Name your workspace"
            sub="Add a name and a first project. Flowline sets up the steps and roles."
        />
        <SetupField
            id="setup-org"
            label="Workspace name"
            value={orgName}
            placeholder="Acme Robotics"
            hint="Usually your team or company."
            error={orgError}
            autoComplete="organization"
            first={True}
            onChange={onOrg}
        />
        <SetupField
            id="setup-project"
            label="First project"
            value={projectName}
            placeholder="Website redesign"
            hint="You can add more projects later."
            error={projectError}
            onChange={onProject}
        />
        {
            if saveError {
                <SaveError key="err" message={saveError} />
            }
        }
        <Button type="submit" disabled={busy} className="h-10 w-full font-semibold">
            {
                if busy {
                    <Spinner key="sp" />
                }
            }
            {"Creating…" if busy else "Continue"}
        </Button>
    </form>;
}
