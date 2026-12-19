impl PhoneRow(row: ShotRow, step: ShotStep) -> JsxElement {
    counts = row.check.split("/") if row.check else [];
    return <div
        className="grid min-h-16 grid-cols-[16px_minmax(0,1fr)_auto] content-center items-center gap-x-3 gap-y-0.5 border-t border-border-subtle px-4"
    >
        <StepIcon color={step.color} kind={step.kind} />
        <span className="truncate font-medium">{row.title}</span>
        <span className="col-start-3 row-span-2 row-start-1 flex">
            <AvatarStack names={row.who} />
        </span>
        <span
            className="col-start-2 row-start-2 flex items-center gap-2 text-[12px] text-text-secondary"
        >
            <span className={"num" + (" text-danger" if row.late else "")}>
                {row.due or "No date"}
            </span>
            {
                if len(counts) == 2 {
                    <span key="check" className="num flex items-center gap-1">
                        <ProgressRing done={int(counts[0])} total={int(counts[1])} />
                        {row.check}
                    </span>
                }
            }
            {
                if row.high {
                    <span key="high">High</span>
                }
            }
            {
                if row.gh {
                    <span key="gh" className="num">{row.gh}</span>
                }
            }
        </span>
    </div>;
}

impl PhoneShot -> JsxElement {
    return <div
        role="img"
        aria-label="The Flowline board on a phone with sample tasks: the To do and Doing steps of one project, each with its tasks stacked under it."
        className="lp-shot aspect-auto md:hidden"
    >
        <div
            className="pointer-events-none text-[13.5px] leading-[1.45] [--kind-knockout:var(--bg-canvas)]"
        >
            <div className="flex h-12 items-center gap-2 px-4 text-[17px] font-semibold"><span
                    className="size-2.5 shrink-0 rounded-[3px] bg-project-1"
                />
                Checkout rewrite
            </div>
            {
                for s in SHOT_STEPS[:PHONE_STEPS] {
                    <div key={s.name}>
                        <div className="flex h-11 items-center gap-2 border-t px-4 font-semibold">
                            <StepIcon color={s.color} kind={s.kind} />
                            {s.name}
                            <span className="num text-[12px] font-normal text-text-tertiary">
                                {str(s.count)}
                            </span>
                        </div>
                        {
                            for r in s.rows {
                                <PhoneRow key={r.title} row={r} step={s} />
                            }
                        }
                    </div>
                }
            }
        </div>
    </div>;
}
