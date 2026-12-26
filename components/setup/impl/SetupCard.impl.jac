impl SetupCard(
    orgName: str,
    projectName: str,
    orgError: str,
    projectError: str,
    saveError: str,
    busy: bool,
    steps: list[StepView],
    onOrg: Callable[[str], any],
    onProject: Callable[[str], any],
    onSubmit: Callable[[any], any],
) -> JsxElement {
    return <div
        data-setup-card="true"
        className="surface grid grid-cols-1 overflow-hidden rounded-xl md:grid-cols-[minmax(0,1fr)_minmax(0,24rem)]"
    >
        <form
            onSubmit={onSubmit}
            noValidate={True}
            className="flex min-w-0 flex-col gap-6 p-4 sm:p-8"
        >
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
                hint="You can add more projects later in Settings."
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
                {"Creating…" if busy else "Create workspace"}
            </Button>
        </form>
        <SetupSteps steps={steps} />
    </div>;
}
