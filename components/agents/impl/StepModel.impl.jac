impl StepModel(
    draft: dict[str, any],
    models: list[list[str]],
    onField: Callable[[str, any], any],
    onGoKeys: Callable[[], any],
) -> JsxElement {
    offered = modelsFor(draft, models);
    keyName = keyFor(draft["runner"]) if codes(draft) else "";
    if len(offered) == 0 {
        return <KeyNeeded
            text={(codingAgent(draft["runner"]) + " takes a model of " + keyName + " only, and no key for it is saved yet. Add it first: the agent cannot be saved without it, and this draft is not kept.") if keyName else "No API key yet. Agents run on your own key, so Flowline never spends its tokens on your work. You can create the agent now and add a key after."}
            onGoKeys={onGoKeys}
        />;
    }
    return <div className="grid max-w-sm gap-2">
        <Label htmlFor="agent-model">Model</Label>
        <select
            id="agent-model"
            className="h-8 rounded-sm border bg-card px-2 text-[13px]"
            value={draft["model"]}
            onChange={lambda (e: any) { onField("model", e.target.value) }}
        >
            <option value="">Choose a model</option>
            {
                for m in offered {
                    <option key={m[0]} value={m[0]}>{m[1]}</option>
                }
            }
        </select>
        <p className="meta">
            {(codingAgent(draft["runner"]) + " takes a model of " + keyName + " only.")
                if keyName
                else "From the keys saved under Models and keys."}
        </p>
    </div>;
}
