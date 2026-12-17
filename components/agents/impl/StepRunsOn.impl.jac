impl StepRunsOn(
    draft: dict[str, any],
    repos: list[RepoView],
    models: list[list[str]],
    onField: Callable[[str, any], any],
    onGoKeys: Callable[[], any],
) -> JsxElement {
    runner: str = draft["runner"];
    keyName = keyFor(runner);
    return <div className="flex flex-col gap-5">
        <div className="grid grid-cols-1 gap-2">
            <Label>Coding agent</Label>
            <div className="flex flex-wrap gap-2">
                {
                    for row in ACP_AGENTS {
                        <PickChip
                            key={row["key"]}
                            label={row["name"]}
                            on={row["key"] == runner}
                            onClick={lambda { onField("runner", row["key"]) }}
                        />
                    }
                }
            </div>
            {
                if keyName != "" and len(modelsFor(draft, models)) == 0 {
                    <KeyNeeded
                        key="key"
                        text={codingAgent(runner) + " runs on your own key for " + keyName + ", and none is saved yet. Add it first: the agent cannot be saved without it, and this draft is not kept."}
                        onGoKeys={onGoKeys}
                    />
                }
            }
            <p className="meta">
                    For now a run only reads the repository and ends with what it would change. It edits nothing, runs no command and opens no pull request.
                </p>
        </div>
        <div className="grid grid-cols-1 gap-2">
            <Label htmlFor="agent-repo">Repository</Label>
            <select
                id="agent-repo"
                className="h-11 w-full min-w-0 rounded-sm border bg-card px-2 text-[13px] lg:h-8"
                value={draft["repo_id"]}
                onChange={lambda (e: any) { onField("repo_id", e.target.value) }}
            >
                <option value="">The task's or its project's own</option>
                {
                    for r in repos {
                        <option key={r.id} value={r.id}>
                            {r.full_name + " (" + r.project_name + ")"}
                        </option>
                    }
                }
            </select>
            <p className="meta">
                {"No repository is connected yet, and a run needs one. Connect it under Workspace, "
                    "GitHub."
                    if len(repos) == 0
                    else "A task from a GitHub issue uses that issue's repository, and a project "
                        "with one repository uses that one. Any other task needs one picked here."}
            </p>
        </div>
        <div className="grid grid-cols-1 gap-2">
            <Label htmlFor="agent-commands">Allowed commands</Label>
            <Textarea
                id="agent-commands"
                rows={3}
                className="max-h-40 font-mono text-[12.5px]"
                placeholder="For example npm test"
                value={"\n".join(draft["commands"])}
                onChange={lambda (e: any) { onField("commands", e.target.value.split("\n")) }}
            />
            <p className="meta">
                {"What it may run without asking, once a run can use commands. One a line, up to "
                    + str(AGENT_SETUP["commands"])
                    + "."}
            </p>
        </div>
    </div>;
}
