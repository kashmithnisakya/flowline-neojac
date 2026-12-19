impl SetupCard(
    orgName: str,
    projectName: str,
    orgError: str,
    projectError: str,
    saveError: str,
    busy: bool,
    steps: list[dict[str, any]],
    onOrg: Callable[[str], any],
    onProject: Callable[[str], any],
    onSubmit: Callable[[any], any],
) -> JsxElement {
    return <form
        onSubmit={onSubmit}
        noValidate={True}
        data-setup-card="true"
        className="surface flex flex-col gap-6 rounded-xl p-4 sm:p-8"
    >
        <StepTitle
            title="Name your workspace"
            sub="You run it. Flowline sets up its flow line and roles."
        />
        <div className="grid gap-2">
            <Label htmlFor="setup-org" className={FIELD_LABEL}>Team or company</Label>
            <Input
                id="setup-org"
                value={orgName}
                autoComplete="organization"
                aria-invalid={orgError != ""}
                aria-describedby={"setup-org-error" if orgError else None}
                onChange={lambda (e: any) { onOrg(e.target.value) }}
                placeholder="Acme Robotics"
                autoFocus={True}
                className="h-10"
            />
            {
                if orgError {
                    <FieldError key="org" id="setup-org-error" message={orgError} />
                }
            }
        </div>
        <div className="grid gap-2">
            <Label htmlFor="setup-project" className={FIELD_LABEL}>First project</Label>
            <Input
                id="setup-project"
                value={projectName}
                aria-invalid={projectError != ""}
                aria-describedby={"setup-project-error" if projectError else "setup-project-hint"}
                onChange={lambda (e: any) { onProject(e.target.value) }}
                placeholder="Website redesign"
                className="h-10"
            />
            {
                if projectError {
                    <FieldError key="project" id="setup-project-error" message={projectError} />
                } else {
                    <p key="hint" id="setup-project-hint" className="meta">
                        You can add more projects later from Workspace.
                    </p>
                }
            }
        </div>
        <SetupSteps steps={steps} />
        {
            if saveError {
                <SaveError key="err" message={saveError} />
            }
        }
        <div className="flex justify-end">
            <Button type="submit" disabled={busy} className="h-10 px-4 font-semibold">
                {
                    if busy {
                        <Spinner key="sp" />
                    }
                }
                {"Setting up…" if busy else "Continue"}
            </Button>
        </div>
    </form>;
}
