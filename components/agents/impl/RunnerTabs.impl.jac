impl RunnerTabs(picked: str, onPick: Callable[[str], any]) -> JsxElement {
    return <div className="grid gap-2">
        <Label id="runner-tabs">Coding agent</Label>
        <div className="flex h-8 items-center">
            <div
                role="group"
                aria-labelledby="runner-tabs"
                className="inline-flex h-7 w-fit gap-0.5 rounded-[7px] bg-bg-hover p-0.5"
            >
                {
                    for a in ACP_AGENTS {
                        <button
                            key={a["key"]}
                            type="button"
                            tabIndex={0}
                            aria-pressed={picked == a["key"]}
                            className={"h-6 rounded-[5px] px-3 text-ui transition-colors " + ("bg-card font-medium text-text-primary ring-1 ring-border" if picked == a["key"] else "text-text-secondary hover:text-text-primary")}
                            onClick={lambda { onPick(str(a["key"])) }}
                        >{a["name"]}</button>
                    }
                }
            </div>
        </div>
    </div>;
}
