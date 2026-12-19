impl modelOptions -> list[list[str]] {
    out: list[list[str]] = [];
    for p in AI_PROVIDERS {
        for m in p["models"] {
            out.append([p["key"] + ":" + m, modelShort(m)]);
        }
    }
    return out;
}

impl AgentSheet(
    open: bool,
    draft: dict[str, any],
    repos: list[RepoView],
    refused: str,
    saving: bool,
    onField: Callable[[str, any], any],
    onSave: Callable[[], any],
    onOpenChange: Callable[[bool], any],
) -> JsxElement {
    return <Sheet open={open} onOpenChange={lambda (o: bool) { onOpenChange(o) }}>
        <SheetContent
            side="right"
            className="flex flex-col gap-4 bg-popover p-5 data-[side=right]:w-full data-[side=right]:sm:max-w-[440px]"
        >
            <SheetHeader className="p-0">
                <SheetTitle className="flex items-center gap-2">
                    <AiMark />
                    {"Edit the " + draft["name"] + " agent"}
                </SheetTitle>
                <SheetDescription>
                        Its role, steps and duty come from the role. For now a run reads the repository and reports what it would change.
                    </SheetDescription>
            </SheetHeader>
            {
                if refused != "" {
                    <ErrorNote key="refused" message={refused} />
                }
            }
            <div className="grid gap-2">
                <Label htmlFor="agent-brief">Brief</Label>
                <Textarea
                    id="agent-brief"
                    rows={6}
                    maxLength={AGENT_SETUP["prompt"]}
                    className="text-ui"
                    value={draft["prompt"]}
                    onChange={lambda (e: any) { onField("prompt", e.target.value) }}
                />
            </div>
            <div className="grid gap-2">
                <Label htmlFor="agent-model">Model</Label>
                <PickMenu
                    id="agent-model"
                    value={draft["model"]}
                    options={modelOptions()}
                    placeholder="Choose a model"
                    onPick={lambda (picked: str) { onField("model", picked) }}
                />
            </div>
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
            <SheetFooter className="mt-auto flex-row justify-end gap-2 p-0">
                <Button variant="ghost" onClick={lambda { onOpenChange(False) }}>Cancel</Button>
                <Button disabled={saving} onClick={lambda { onSave() }}>
                    {"Saving…" if saving else "Save"}
                </Button>
            </SheetFooter>
        </SheetContent>
    </Sheet>;
}
