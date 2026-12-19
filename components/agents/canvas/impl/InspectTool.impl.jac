impl InspectTool(tool: str, access: dict[str, bool], onTool: Callable[[str], any]) -> JsxElement {
    kind = toolKind(tool);
    does = "";
    for t in AGENT_TOOLS {
        if t["key"] == tool {
            does = t["does"];
        }
    }
    return <div className="grid gap-2">
        <Label htmlFor="insp-tool">Tool</Label>
        <PickMenu
            id="insp-tool"
            value={tool}
            options={[[t["key"], t["key"] + " (" + t["kind"] + ")"] for t in offeredTools([tool], False)]}
            onPick={lambda (picked: str) { onTool(picked) }}
        />
        <p className="meta">{does}</p>
        {
            if not covers(access, kind) {
                <p
                    key="lock"
                    className="rounded-md border border-dashed border-ai bg-ai-wash p-2 text-[13px]"
                >
                    {"This agent has no "
                        + kind
                        + " access, so this tool is refused. Change access under Edit."}
                </p>
            }
        }
    </div>;
}
