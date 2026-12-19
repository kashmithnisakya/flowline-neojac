impl InspectPrompt(text: str, onText: Callable[[str], any]) -> JsxElement {
    return <div className="grid gap-2">
        <Label htmlFor="insp-brief">Brief</Label>
        <Textarea
            id="insp-brief"
            rows={7}
            maxLength={AGENT_SETUP["prompt"]}
            className="text-ui"
            value={text}
            onChange={lambda (e: any) { onText(e.target.value) }}
        />
        <div className="flex flex-wrap gap-1.5 max-lg:gap-y-4">
            {
                for v in VARS {
                    <button
                        key={v}
                        type="button"
                        className="h-7 rounded-sm border px-1.5 font-mono text-meta hover:bg-accent"
                        onClick={lambda { onText(text + (" " if text else "") + v) }}
                    >{v}</button>
                }
            }
        </div>
        <p className="meta">
            A run is given the task's title, notes and checklist, then this. Each word above is filled in from the task.
        </p>
    </div>;
}
