impl SkillHead(
    agent: AgentView,
    editing: bool,
    dirty: bool,
    saving: bool,
    onBack: Callable[[], any],
    onEdit: Callable[[], any],
    onReplace: Callable[[str], any],
    onDiscard: Callable[[], any],
    onSave: Callable[[], any],
    onModel: Callable[[str], any],
    onChoose: Callable[[], any],
) -> JsxElement {
    edited = agent.prompt != agent.starting;
    return <header className="flex flex-col gap-3 border-b px-4 py-4 @min-[44rem]:px-6">
        <button
            type="button"
            id="skill-back"
            tabIndex={0}
            className="-ml-1 flex w-fit scroll-mt-16 items-center gap-1 text-ui font-medium text-text-secondary hover:text-text-primary @min-[44rem]:hidden"
            onClick={lambda { onBack() }}
        ><Chevron facing="left" />
            Agents
        </button>
        <div className="flex flex-wrap items-start gap-x-4 gap-y-3">
            <div className="min-w-0 flex-1 basis-48">
                <h2 id="skill-title" className="section-title">{agent.name}</h2>
                <p
                    className="meta"
                    data-skill-source={"edited" if edited else "flowline"}
                >
                    {"Skill file. "
                        + ("Edited by you" if edited else "Flowline's version")}
                </p>
            </div>
            <div className="flex shrink-0 items-center gap-2">
                {
                    if not editing {
                        <Button
                            key="edit"
                            id="skill-edit"
                            variant="outline"
                            onClick={lambda { onEdit() }}
                        >Edit skill</Button>
                    }
                }
                {
                    if editing {
                        <Button
                            key="leave"
                            variant="ghost"
                            onClick={lambda {
                                if not saving {
                                    onDiscard();
                                }
                            }}
                        >{"Discard" if dirty else "Done"}</Button>
                    }
                }
                {
                    if editing and dirty {
                        <Button
                            key="save"
                            aria-disabled={saving}
                            onClick={lambda {
                                if not saving {
                                    onSave();
                                }
                            }}
                        >{"Saving…" if saving else "Save"}</Button>
                    }
                }
                <SkillMenu agent={agent} onReplace={onReplace} />
            </div>
        </div>
        <div
            className="flex flex-wrap items-center gap-x-2 gap-y-3 text-ui text-text-secondary"
        >
            <label htmlFor="skill-model">
                Runs on <span
                    data-skill-agent={agent.runner}
                    className="font-medium text-text-primary"
                >{codingAgent(agent.runner)}</span>,
            </label>
            <div className="w-40">
                <PickMenu
                    id="skill-model"
                    value={agent.model}
                    options={modelOptions(agent.runner)}
                    placeholder="Choose a model"
                    onPick={onModel}
                />
            </div>
            <button
                type="button"
                id="skill-agent"
                tabIndex={0}
                className="ml-4 underline decoration-border-strong underline-offset-[3px] hover:text-text-primary hover:decoration-current max-lg:ml-0"
                onClick={lambda { onChoose() }}
            >Use another agent for this role</button>
        </div>
    </header>;
}
