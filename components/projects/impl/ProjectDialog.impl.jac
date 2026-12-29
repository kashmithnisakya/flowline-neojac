impl ProjectDialog(
    open: bool,
    editing: bool,
    name: str,
    description: str,
    saving: bool,
    onName: Callable[[str], any],
    onDescription: Callable[[str], any],
    onOpenChange: Callable[[bool], any],
    onSave: Callable[[], any],
    repos: list[RepoView] = [],
    repoDraft: str = "",
    onRepoDraft: Callable[[str], any] = None,
    mainRepo: str = "",
    onMainRepo: Callable[[str], any] = None,
    onRemoveRepo: Callable[[str], any] = None,
    projectId: str = "",
    onItsOwn: bool = False,
    onChanged: Callable[[], any] = None,
) -> JsxElement {
    return <Dialog open={open} onOpenChange={onOpenChange}>
        <DialogContent className="bg-card">
            <DialogHeader>
                <DialogTitle>
                    {"Edit project" if editing else "New project"}
                </DialogTitle>
            </DialogHeader>
            <div className="grid gap-4 py-2">
                <div className="grid gap-2">
                    <Label>Name</Label>
                    <Input
                        value={name}
                        onChange={lambda (e: any) { onName(e.target.value) }}
                    />
                </div>
                <div className="grid gap-2">
                    <Label>Description</Label>
                    <Textarea
                        value={description}
                        onChange={lambda (e: any) { onDescription(e.target.value) }}
                    />
                </div>
                <div className="grid gap-2">
                    <Label>
                        {"Repositories" if editing else "GitHub repository (optional)"}
                    </Label>
                    {
                        if editing and len(repos) > 0 {
                            <ProjectRepos
                                key="repos"
                                repos={repos}
                                mainRepo={mainRepo}
                                onMain={onMainRepo}
                                onRemove={onRemoveRepo}
                            />
                        }
                    }
                    <Input
                        placeholder="Paste a GitHub link, or org/repo"
                        value={repoDraft}
                        onChange={lambda (e: any) {
                            if onRepoDraft {
                                launch(onRepoDraft(e.target.value));
                            }
                        }}
                    />
                </div>
                {
                    if editing and projectId {
                        <OnItsOwn
                            key="own"
                            projectId={projectId}
                            on={onItsOwn}
                            onChanged={onChanged}
                        />
                    }
                }
            </div>
            <DialogFooter>
                <Button variant="outline" onClick={lambda { onOpenChange(False) }}>
                        Cancel
                    </Button>
                <Button onClick={onSave} disabled={saving or not name.strip()}>
                    {
                        if saving {
                            <Spinner key="sp" />
                        }
                    }
                    {"Saving…" if saving else "Save"}
                </Button>
            </DialogFooter>
        </DialogContent>
    </Dialog>;
}
