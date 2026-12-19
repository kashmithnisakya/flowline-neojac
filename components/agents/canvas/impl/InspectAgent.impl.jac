impl InspectAgent(runner: str, model: str, onModel: Callable[[str], any]) -> JsxElement {
    return <div className="grid gap-3">
        <div className="grid gap-1">
            <span className="text-meta text-muted-foreground">Agent</span>
            <span className="text-ui">{codingAgent(runner or "claude")}</span>
        </div>
        <div className="grid gap-2">
            <Label htmlFor="insp-model">Model</Label>
            <PickMenu
                id="insp-model"
                value={model}
                options={modelOptions()}
                placeholder="Choose a model"
                onPick={lambda (picked: str) { onModel(picked) }}
            />
        </div>
        <p
            className="meta"
        >The run talks to it over the Agent Client Protocol, in a sandbox, on your workspace's key.</p>
    </div>;
}
