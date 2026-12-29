impl KeyCap(combo: str) -> JsxElement {
    return <>
        <kbd aria-hidden="true" className={CAP}>{keyName(combo)}</kbd>
        <span className="sr-only">{keySpoken(combo)}</span>
    </>;
}

impl KeyGroup(group: str, title: str) -> JsxElement {
    return <section
        data-key-group={group}
        className={PLACE.get(group, "sm:col-start-1")}
    >
        <h3 className="meta pb-2">{title}</h3>
        <dl className="border-b">
            {
                for (i, row) in enumerate(rowsOf(group)) {
                    <div key={str(i)} data-key-row={row[1]} className={ROW}>
                        <dt className="flex items-center gap-1">
                            {
                                for (j, part) in enumerate(row[1].split(" ")) {
                                    if part == "or" or part == "to" {
                                        <span key={str(j)} className="meta">
                                            {part}
                                        </span>
                                    } else {
                                        <KeyCap key={str(j)} combo={part} />
                                    }
                                }
                            }
                        </dt>
                        <dd className="min-w-0 text-ui text-text-primary">{row[2]}</dd>
                    </div>
                }
            }
        </dl>
    </section>;
}

impl KeyboardSheet(open: bool, onOpenChange: Callable[[bool], any]) -> JsxElement {
    has openerRef: Ref[any] = Ref(),
        placeRef: Ref[any] = Ref();

    useEffect(
        lambda -> any {
            onFocus = lambda (e: any) {
                spot: any = e.target;
                if spot
                    and getattr(spot, "closest", None)
                    and not spot.closest("[role=dialog]")
                {
                    placeRef.current = spot;
                }
            };
            window.addEventListener("focusin", onFocus);
            return lambda { window.removeEventListener("focusin", onFocus); };
        },
        [],
    );

    def giveBack(e: Event) {
        back: any = openerRef.current;
        if back and not back.isConnected {
            back = placeRef.current;
        }
        if back and back.isConnected and back != document.body {
            e.preventDefault();
            back.focus({"preventScroll": True});
        }
    }

    return <Dialog open={open} onOpenChange={onOpenChange}>
        <DialogContent
            data-keyboard-sheet="true"
            className="gap-6 bg-popover p-6 sm:max-w-[680px]"
            onOpenAutoFocus={lambda (e: Event) { openerRef.current = document.activeElement; }}
            onCloseAutoFocus={giveBack}
        >
            <DialogHeader>
                <DialogTitle>Keyboard</DialogTitle>
                <DialogDescription>
                    A key on its own waits while you type in a field.
                </DialogDescription>
            </DialogHeader>
            <div className="grid gap-x-8 gap-y-6 sm:grid-cols-2">
                {
                    for g in KEY_GROUPS {
                        <KeyGroup key={g[0]} group={g[0]} title={g[1]} />
                    }
                }
            </div>
        </DialogContent>
    </Dialog>;
}
