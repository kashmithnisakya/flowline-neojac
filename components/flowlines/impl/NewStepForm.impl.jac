impl NewStepForm(
    name: str,
    problem: str = "",
    saving: bool = False,
    onName: Callable[[str], any] = None,
    onCommit: Callable[[], any] = None,
    onCancel: Callable[[], any] = None,
) -> JsxElement {
    return <div className="flex flex-col gap-3 overflow-y-auto p-5">
        <h2 className="section-title text-sm">New step</h2>
        <Input
            aria-label="Step name"
            className="h-8"
            value={name}
            placeholder="What should this step be called?"
            autoFocus={True}
            aria-invalid={bool(problem)}
            onChange={lambda (e: any) {
                if onName {
                    launch(onName(e.target.value));
                }
            }}
            onKeyDown={lambda (e: any) {
                if e.key == "Enter" and onCommit {
                    launch(onCommit());
                }
            }}
        />
        {
            if problem {
                <p key="problem" role="alert" className="text-xs text-destructive">{problem}</p>
            }
        }
        <div className="flex gap-2">
            <Button
                size="sm"
                disabled={saving or not name.strip()}
                onClick={lambda {
                    if onCommit {
                        launch(onCommit());
                    }
                }}
            >
                    Add to canvas
                </Button>
            <Button
                size="sm"
                variant="ghost"
                onClick={lambda {
                    if onCancel {
                        launch(onCancel());
                    }
                }}
            >
                    Cancel
                </Button>
        </div>
        <p className="meta">
                Kind, colour and owner can be set once it is on the canvas.
            </p>
    </div>;
}
