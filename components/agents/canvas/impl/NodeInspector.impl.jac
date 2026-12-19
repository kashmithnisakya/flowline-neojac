impl NodeInspector(
    agent: AgentView,
    draft: dict[str, any],
    item: dict[str, any],
    steps: list[StepView],
    roles: list[RoleView],
    repos: list[RepoView],
    onField: Callable[[str, any], any],
) -> JsxElement {
    if "id" not in item {
        return <p className="text-ui text-muted-foreground">
                Pick a node to see its setting. Drag a node by its header to move it.
            </p>;
    }
    key = item["id"];
    return <div className="flex flex-col gap-3">
        <h3 className="text-section font-semibold">{NODE_TITLES[key]}</h3>
        {
            if key == "brief" {
                <InspectPrompt
                    key="brief"
                    text={draft["prompt"]}
                    onText={lambda (v: str) { onField("prompt", v) }}
                />
            } elif key == "agent" {
                <InspectAgent
                    key="agent"
                    runner={agent.runner}
                    model={draft["model"]}
                    onModel={lambda (v: str) { onField("model", v) }}
                />
            } elif key == "allowed" {
                <AllowedFields key="allowed" draft={draft} repos={repos} onField={onField} />
            } else {
                <InspectFixed key={key} lines={fixedLines(key, agent, steps, roles)} />
            }
        }
    </div>;
}
