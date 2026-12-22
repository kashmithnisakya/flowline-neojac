impl SkillPane(
    agent: AgentView,
    draft: str | None,
    refused: str,
    saving: bool,
    onBack: Callable[[], any],
    onEdit: Callable[[], any],
    onText: Callable[[str], any],
    onReplace: Callable[[str], any],
    onDiscard: Callable[[], any],
    onSave: Callable[[], any],
    onModel: Callable[[str], any],
    onChoose: Callable[[], any],
) -> JsxElement {
    editing = draft is not None;
    text = draft if draft is not None else agent.prompt;
    over = len(text) > AGENT_SETUP["prompt"];
    return <section
        aria-labelledby="skill-title"
        data-skill={agent.id}
        className="flex min-h-0 min-w-0 flex-1 flex-col"
    >
        <SkillHead
            agent={agent}
            editing={editing}
            dirty={editing and text != agent.prompt}
            saving={saving}
            onBack={onBack}
            onEdit={onEdit}
            onReplace={onReplace}
            onDiscard={onDiscard}
            onSave={onSave}
            onModel={onModel}
            onChoose={onChoose}
        />
        <div
            className="flex min-h-0 flex-1 flex-col gap-3 px-4 py-4 @min-[44rem]:px-6 lg:@min-[44rem]:overflow-y-auto"
        >
            {
                if refused {
                    <div key="refused" id="skill-refused" role="alert">
                        <ErrorNote message={refused} />
                    </div>
                }
            }
            {
                if editing {
                    <Textarea
                        key="edit"
                        id="skill-text"
                        aria-label={"Skill file for " + agent.name}
                        aria-invalid={over}
                        aria-describedby={"skill-refused" if refused else None}
                        readOnly={saving}
                        spellCheck={True}
                        className="field-sizing-fixed min-h-[50dvh] flex-1 resize-none font-mono lg:@min-[44rem]:min-h-60"
                        value={text}
                        onChange={lambda (e: any) { onText(e.target.value) }}
                    />
                } else {
                    <Markdown key="read" text={text} className="max-w-[66ch] text-reading" />
                }
            }
        </div>
        <footer
            className="flex flex-wrap items-start gap-x-4 gap-y-1 border-t px-4 py-3 text-meta text-text-secondary @min-[44rem]:px-6"
        >
            <p className="flex min-w-0 flex-1 basis-64 gap-2">
                <LockIcon className="mt-0.5 text-text-tertiary" />
                {ALWAYS}
            </p>
            {
                if editing {
                    <span
                        key="count"
                        data-skill-count="true"
                        className={"num shrink-0" + (" text-destructive" if over else "")}
                    >
                        {countText(len(text))
                            + " of "
                            + countText(AGENT_SETUP["prompt"])
                            + " characters"}
                    </span>
                }
            }
        </footer>
    </section>;
}
