impl FigureNote(c: dict[str, any]) -> JsxElement {
    if c["pending"] {
        return <Skeleton className="my-[3px] h-3 w-28" />;
    }
    return <p
        className={"min-h-[18px] text-meta leading-[18px] " + ("text-danger" if c["noteAlarm"] else "text-text-tertiary")}
        title={c["hint"] or None}
        data-figure-note=""
    >{c["note"]}</p>;
}

impl OverviewFigures(
    figures: list[dict[str, any]], placeholder: bool = False
) -> JsxElement {
    cells = [plainFigure(l, "", True) for l in FIGURE_LABELS]
        if placeholder
        else figures;
    return <dl
        className="grid grid-cols-2 gap-2 @min-[40rem]:grid-cols-4"
        aria-busy={placeholder}
    >
        {
            for c in cells {
                <div
                    key={c["label"]}
                    className="surface flex min-w-0 flex-col rounded-xl p-4"
                    data-figure={c["label"]}
                >
                    <dt className="order-2 text-meta text-text-secondary">
                        {c["label"]}
                    </dt>
                    <dd className="order-1 flex items-end justify-between gap-3">
                        <span
                            className={"num font-display text-display font-bold tracking-tight " + ("text-danger" if c["alarm"] else "")}
                            data-figure-value=""
                        >
                            {c["value"] or <Skeleton className="my-[3px] h-8 w-12" />}
                        </span>
                        {
                            if c["pending"] {
                                <Skeleton
                                    key="line"
                                    className="mb-2 h-4 w-18 min-w-0 shrink"
                                />
                            } elif len(c["weeks"]) > 1 {
                                <Spark
                                    key="line"
                                    values={c["weeks"]}
                                    label={c["weeksLabel"]}
                                />
                            }
                        }
                    </dd>
                    <dd className="order-3"><FigureNote c={c} /></dd>
                </div>
            }
        }
    </dl>;
}
