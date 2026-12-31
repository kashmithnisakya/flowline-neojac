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
    repoDraft: str = "",
    onRepoDraft: Callable[[str], any] = None,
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
                    <Label htmlFor="project-name">Name</Label>
                    <Input
                        id="project-name"
                        value={name}
                        onChange={lambda (e: any) { onName(e.target.value) }}
                    />
                </div>
                <div className="grid gap-2">
                    <Label htmlFor="project-description">Description</Label>
                    <Textarea
                        id="project-description"
                        value={description}
                        onChange={lambda (e: any) { onDescription(e.target.value) }}
                    />
                </div>
                {
                    if not editing {
                        <div key="repo" className="grid gap-2">
                            <Label
                                htmlFor="project-repo"
                            >GitHub repository (optional)</Label>
                            <Input
                                id="project-repo"
                                placeholder="Paste a GitHub link, or org/repo"
                                value={repoDraft}
                                onChange={lambda (e: any) {
                                    if onRepoDraft {
                                        launch(onRepoDraft(e.target.value));
                                    }
                                }}
                            />
                        </div>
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
