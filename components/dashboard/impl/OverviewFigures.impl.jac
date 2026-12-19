impl FigureNote(c: dict[str, any]) -> JsxElement {
    if c["pending"] {
        return <Skeleton className="my-[3px] h-3 w-28" />;
    }
    return <p
        className={"min-h-[18px] text-[12px] leading-[18px] " + ("text-danger" if c["noteAlarm"] else "text-text-tertiary")}
        title={c["hint"] or None}
        data-figure-note=""
    >{c["note"]}</p>;
}

impl OverviewFigures(figures: list[dict[str, any]], placeholder: bool = False) -> JsxElement {
    cells = [plainFigure(l, "", True) for l in FIGURE_LABELS] if placeholder else figures;
    return <dl
        className="surface grid grid-cols-2 rounded-xl @min-[40rem]:grid-cols-4"
        aria-busy={placeholder}
    >
        {
            for (i, c) in enumerate(cells) {
                <div
                    key={c["label"]}
                    className={"min-w-0 border-border-subtle px-4 py-3.5 " + RULES[i]}
                    data-figure={c["label"]}
                >
                    <dt className="meta">{c["label"]}</dt>
                    <dd>
                        <div className="flex items-end justify-between gap-3">
                            <span
                                className={"page-title num text-[26px] " + ("text-danger" if c["alarm"] else "")}
                            >{c["value"] or <Skeleton className="my-1.5 h-5 w-10" />}</span>
                            {
                                if c["pending"] {
                                    <Skeleton key="line" className="mb-1 h-4 w-18 min-w-0 shrink" />
                                } elif len(c["weeks"]) > 1 {
                                    <Spark key="line" values={c["weeks"]} label={c["weeksLabel"]} />
                                }
                            }
                        </div>
                        <FigureNote c={c} />
                    </dd>
                </div>
            }
        }
    </dl>;
}
