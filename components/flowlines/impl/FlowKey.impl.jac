impl Wire(soft: bool = False) -> JsxElement {
    return <svg
        width={22}
        height={8}
        aria-hidden="true"
        className={"text-wire" if soft else "text-text-secondary"}
    >
        <path
            d="M1 4 H21"
            stroke="currentColor"
            strokeWidth={1.5 if soft else 2}
            strokeLinecap="round"
        />
    </svg>;
}

impl FlowKey(
    usedKinds: list[str],
    showBack: bool = False,
    issues: list[str] = [],
    facts: JsxElement = None,
    factsOnly: bool = False,
) -> JsxElement {
    extra = len(issues) - 1;
    return <div
        aria-label="Key"
        className="flex min-w-0 flex-wrap items-center gap-x-4 gap-y-2 border-t bg-card px-4 py-2 text-meta text-text-secondary"
    >
        {facts}
        {
            if not factsOnly {
                <span key="key" className="contents">
                    {
                        for k in usedKinds {
                            <span key={k} className="inline-flex items-center gap-2">
                                <KindGlyph
                                    kind={k}
                                    size={14}
                                    className={KIND_TONE[k] if k in KIND_TONE else "text-subtle"}
                                />
                                {KIND_LABEL[k]}
                            </span>
                        }
                    }
                    <span className="inline-flex items-center gap-2"><Wire
                        />Moves forward</span>
                    {
                        if showBack {
                            <span
                                key="back"
                                className="inline-flex items-center gap-2"
                            ><Wire soft={True} />Sends back or loops
                            </span>
                        }
                    }
                </span>
            }
        }
        {
            if len(issues) > 0 {
                <span
                    key="issues"
                    className="inline-flex min-w-0 items-center gap-1 text-warning"
                    title={" ".join(issues)}
                >
                    <WarnIcon size={14} className="shrink-0" />
                    <span className="truncate">
                        {issues[0]
                            + (" (+" + str(extra) + " more)" if extra > 0 else "")}
                    </span>
                </span>
            }
        }
        {
            if not factsOnly {
                <span
                    key="hint"
                    className="ml-auto hidden items-center gap-1 text-text-tertiary md:inline-flex"
                >
                    Drag to pan ·
                    <span className="kbd">F</span>
                    fits
                </span>
            }
        }
    </div>;
}
