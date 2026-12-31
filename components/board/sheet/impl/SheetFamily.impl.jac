impl stepLabel(kid: TaskRow, keys: list[str], labels: list[str]) -> str {
    for (i, k) in enumerate(keys) {
        if (k == kid.step_id or k == kid.status) and i < len(labels) {
            return labels[i];
        }
    }
    return kid.status;
}

impl SheetFamily(
    family: list[TaskRow],
    total: int,
    done: int,
    keys: list[str],
    labels: list[str],
    onOpen: Callable[[str], any],
) -> JsxElement {
    return <section className="grid gap-2" aria-label="Sub-issues">
        <div className="flex items-baseline justify-between gap-3">
            <h3 className="text-ui font-semibold">Sub-issues</h3>
            <span className="num text-meta text-muted-foreground">
                {str(done) + " of " + str(total) + " done"}
            </span>
        </div>
        <div className="border-t">
            {
                for kid in family {
                    <button
                        key={kid.id}
                        type="button"
                        className="flex w-full items-center gap-2 border-b min-h-8 px-1 py-1 max-lg:min-h-11 text-left text-ui hover:bg-accent"
                        title={"Open " + kid.title}
                        onClick={lambda {
                            if onOpen {
                                launch(onOpen(kid.id));
                            }
                        }}
                    >
                        <span className="num flex-none text-meta text-subtle">
                            {"#" + str(kid.gh_issue_number)}
                        </span>
                        <span className="min-w-0 flex-1 truncate">{kid.title}</span>
                        <span
                            className={"flex-none text-meta " + ("text-success" if kid.status == "Done" else "text-muted-foreground")}
                        >{stepLabel(kid, keys, labels)}</span>
                    </button>
                }
            }
            {
                if len(family) < total {
                    <p
                        key="ghost"
                        className="px-1 py-2 text-meta text-muted-foreground"
                    >
                        {str(total - len(family)) + " more on GitHub, not on the board"}
                    </p>
                }
            }
        </div>
    </section>;
}
