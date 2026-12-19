impl StepWhen(
    draft: dict[str, any],
    steps: list[StepView],
    projects: list[Project],
    onField: Callable[[str, any], any],
    onToggleStep: Callable[[str], any],
    onToggleProject: Callable[[str], any],
) -> JsxElement {
    everywhere = len(draft["projects"]) == 0;
    return <div className="flex flex-col gap-5">
        <div className="grid gap-2">
            <Label>Projects</Label>
            <div className="flex flex-wrap gap-2 max-lg:gap-y-4">
                <PickChip
                    label="All projects"
                    on={everywhere}
                    onClick={lambda { onField("projects", []) }}
                />
                {
                    for p in projects {
                        <PickChip
                            key={jid(p)}
                            label={p.name}
                            on={jid(p) in draft["projects"]}
                            onClick={lambda { onToggleProject(jid(p)) }}
                        />
                    }
                }
            </div>
        </div>
        <div className="grid gap-2">
            <Label>Runs when a task lands on</Label>
            <div className="flex flex-wrap gap-2 max-lg:gap-y-4">
                {
                    for s in steps {
                        <PickChip
                            key={s.id}
                            label={s.name}
                            on={s.id in draft["steps"]}
                            hint={s.kind}
                            onClick={lambda { onToggleStep(s.id) }}
                        />
                    }
                }
            </div>
        </div>
        <div className="grid gap-2">
            <Label htmlFor="agent-event">Or when</Label>
            <PickMenu
                id="agent-event"
                value={draft["event"]}
                options={AGENT_EVENTS}
                onPick={lambda (picked: str) { onField("event", picked) }}
            />
            <p className="meta">
                    Only a task landing on a step runs an agent today. An event is saved for when it does.
                </p>
        </div>
    </div>;
}
