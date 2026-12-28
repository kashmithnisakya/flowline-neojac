impl focusLater(id: str) {
    window.setTimeout(
        lambda {
            found: any = document.getElementById(id);
            if bool(found) {
                found.focus();
            }
        },
        16,
    );
}

impl AgentCommands(
    agent: AgentView, places: list[str], onSave: Callable[[list[str]], any]
) -> JsxElement {
    has draft: str | None = None,
        problem: str = "",
        saving: bool = False;

    async def send(lines: list[str]) {
        saving = True;
        said = await onSave(lines);
        saving = False;
        problem = said;
        if not said {
            draft = None;
            focusLater("commands-edit");
        }
    }
    def save(lines: list[str]) {
        wrong = commandsProblem(lines);
        if wrong {
            problem = wrong;
        } elif not saving {
            launch(send(lines));
        }
    }

    editing = draft is not None;
    lines = commandLines(draft) if draft is not None else agent.commands;
    return <section
        data-agent-commands={agent.id}
        aria-labelledby="commands-title"
        className="flex max-w-[66ch] flex-col gap-3 border-t pt-4"
    >
        <CommandsHead
            agent={agent}
            places={places}
            editing={editing}
            dirty={editing and "\n".join(lines) != "\n".join(agent.commands)}
            saving={saving}
            onEdit={lambda {
                draft = "\n".join(agent.commands);
                focusLater("commands-text");
            }}
            onLeave={lambda {
                draft = None;
                problem = "";
                focusLater("commands-edit");
            }}
            onSave={lambda { save(lines); }}
        />
        {
            if editing {
                <CommandsField
                    key="field"
                    agent={agent}
                    text={draft or ""}
                    count={len(lines)}
                    problem={problem}
                    saving={saving}
                    onText={lambda (text: str) {
                        draft = text;
                        problem = "";
                    }}
                />
            } elif len(agent.commands) > 0 {
                <ul key="list" className="flex flex-col gap-1">
                    {[
                        <li key={c}><code className="font-mono text-ui">{c}</code></li>
                        for c in agent.commands
                    ]}
                </ul>
            } else {
                <p key="none" className="text-ui text-text-secondary">
                    None yet, so no run can test its change.
                </p>
            }
        }
    </section>;
}
