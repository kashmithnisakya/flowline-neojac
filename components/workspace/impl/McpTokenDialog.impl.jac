impl McpTokenDialog(
    open: bool,
    name: str,
    scope: str,
    made: str,
    address: str,
    busy: bool,
    onName: Callable[[str], any],
    onScope: Callable[[str], any],
    onCreate: Callable[[], any],
    onOpenChange: Callable[[bool], any],
) -> JsxElement {
    return <Dialog open={open} onOpenChange={onOpenChange}>
        <DialogContent className="bg-card">
            <DialogHeader>
                <DialogTitle>
                    {"Copy your token" if made else "New access token"}
                </DialogTitle>
                <DialogDescription>
                    {"It is not shown again. Flowline keeps only what it needs to "
                        "recognise it."
                        if made
                        else "An AI client with this token reads this workspace. With "
                            "read and write it also adds, changes and moves tasks."}
                </DialogDescription>
            </DialogHeader>
            {
                if made {
                    <McpTokenMade key="made" token={made} address={address} />
                } else {
                    <form
                        key="form"
                        id="mcp-token-form"
                        className="grid gap-4 py-2"
                        onSubmit={lambda (e: any) {
                            e.preventDefault();
                            launch(onCreate());
                        }}
                    >
                        <div className="grid gap-2">
                            <Label htmlFor="mcp-token-name">Name</Label>
                            <Input
                                id="mcp-token-name"
                                value={name}
                                maxLength={60}
                                placeholder="Claude on my laptop"
                                onChange={lambda (e: any) { onName(e.target.value) }}
                            />
                        </div>
                        <div className="grid gap-2">
                            <Label>Access</Label>
                            <div
                                role="group"
                                aria-label="Access"
                                className="inline-flex w-fit gap-0.5 rounded-[7px] bg-bg-hover p-0.5"
                            >
                                {
                                    for opt in TOKEN_SCOPES {
                                        <button
                                            key={opt[0]}
                                            type="button"
                                            aria-pressed={scope == opt[0]}
                                            className={"h-6 rounded-[5px] px-3 text-ui transition-colors " + ("bg-card font-medium text-text-primary ring-1 ring-border" if scope == opt[0] else "text-text-secondary hover:text-text-primary")}
                                            onClick={lambda { onScope(opt[0]) }}
                                        >{opt[1]}</button>
                                    }
                                }
                            </div>
                        </div>
                    </form>
                }
            }
            <DialogFooter>
                {
                    if made {
                        <Button
                            key="done"
                            onClick={lambda { onOpenChange(False) }}
                        >Done</Button>
                    } else {
                        <Button
                            key="cancel"
                            variant="outline"
                            onClick={lambda { onOpenChange(False) }}
                            disabled={busy}
                        >
                            Cancel
                        </Button>
                    }
                }
                {
                    if not made {
                        <Button
                            key="create"
                            type="submit"
                            form="mcp-token-form"
                            disabled={busy or not name.strip()}
                        >{
                                if busy {
                                    <Spinner key="sp" />
                                }
                            }
                            Create token
                        </Button>
                    }
                }
            </DialogFooter>
        </DialogContent>
    </Dialog>;
}
