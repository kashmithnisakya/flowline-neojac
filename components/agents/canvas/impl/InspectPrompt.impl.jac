impl InspectPrompt(text: str, model: str, onText: Callable[[str], any]) -> JsxElement {
    return <div className="grid gap-2">
        <Label htmlFor="insp-prompt">Prompt</Label>
        <Textarea
            id="insp-prompt"
            rows={7}
            maxLength={AGENT_SETUP["node_text"]}
            className="font-mono text-ui"
            value={text}
            onChange={lambda (e: any) { onText(e.target.value) }}
        />
        <div className="flex flex-wrap gap-1.5 max-lg:gap-y-4">
            {
                for v in VARS {
                    <button
                        key={v}
                        type="button"
                        className="h-6 max-lg:h-7 rounded-sm border px-1.5 font-mono text-meta hover:bg-accent"
                        onClick={lambda { onText(text + (" " if text else "") + v) }}
                    >{v}</button>
                }
            }
        </div>
        <p className="meta">{"Model: " + (model or "none chosen")}</p>
    </div>;
}
