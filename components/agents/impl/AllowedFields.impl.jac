impl AllowedFields(
    draft: dict[str, any], repos: list[RepoView], onField: Callable[[str, any], any]
) -> JsxElement {
    return <div className="grid gap-4">
        <div className="grid gap-2">
            <Label htmlFor="agent-repo">Repository</Label>
            <PickMenu
                id="agent-repo"
                value={draft["repo_id"]}
                options={[["", "The task's or its project's own"]] + [[r.id, r.full_name] for r in repos]}
                onPick={lambda (picked: str) { onField("repo_id", picked) }}
            />
        </div>
        <div className="grid gap-2">
            <Label htmlFor="agent-commands">Allowed commands</Label>
            <Textarea
                id="agent-commands"
                rows={3}
                className="max-h-40 font-mono text-ui"
                placeholder="For example npm test"
                value={"\n".join(draft["commands"])}
                onChange={lambda (e: any) { onField("commands", e.target.value.split("\n")) }}
            />
            <p className="meta">
                {"One a line, up to "
                    + str(AGENT_SETUP["commands"])
                    + ". Saved now, used once a run can run its checks."}
            </p>
        </div>
    </div>;
}
