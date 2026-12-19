impl PeopleStep(
    project: str,
    added: list[MemberView],
    first: str,
    last: str,
    role: str,
    firstError: str,
    saveError: str,
    busy: bool,
    editingId: str,
    onField: Callable[[str, str], any],
    onSubmit: Callable[[any], any],
    onBack: Callable[[], any],
    onSkip: Callable[[], any],
    onContinue: Callable[[], any],
    onEdit: Callable[[MemberView], any],
    onRemove: Callable[[str], any],
    onCancelEdit: Callable[[], any],
) -> JsxElement {
    return <section className="flex flex-col gap-5">
        <StepTitle
            title={"Who works on " + (project or "this project") + "?"}
            sub="Add people now or skip. They are names you assign tasks to, not accounts."
        />
        <div className="surface bg-bg-elevated">
            {
                if len(added) > 0 {
                    <ul key="added" aria-label="People added" className="divide-y border-b">
                        {
                            for m in added {
                                <PersonRow
                                    key={m.id}
                                    member={m}
                                    editing={m.id == editingId}
                                    busy={busy}
                                    onEdit={onEdit}
                                    onRemove={onRemove}
                                />
                            }
                        }
                    </ul>
                }
            }
            <PersonForm
                first={first}
                last={last}
                role={role}
                firstError={firstError}
                busy={busy}
                editing={editingId != ""}
                onField={onField}
                onSubmit={onSubmit}
                onCancel={onCancelEdit}
            />
        </div>
        {
            if saveError {
                <SaveError key="err" message={saveError} />
            }
        }
        <div className="flex flex-wrap items-center gap-2">
            <Button type="button" variant="ghost" onClick={lambda { onBack() }}>
                    Back
                </Button>
            <Button
                type="button"
                variant="ghost"
                disabled={busy}
                className="ml-auto text-muted-foreground"
                onClick={lambda { onSkip() }}
            >
                    Skip for now
                </Button>
            <Button
                type="button"
                disabled={busy}
                className="h-10 px-4 font-semibold"
                onClick={lambda { onContinue() }}
            >
                    Continue
                </Button>
        </div>
    </section>;
}
