impl PhoneRow(row: ShotRow) -> JsxElement {
    step = SHOT_STEPS[row.step];
    return <div
        className="grid min-h-16 grid-cols-[16px_minmax(0,1fr)_auto] content-center items-center gap-x-3 gap-y-0.5 border-t border-border-subtle px-4"
    >
        <StepIcon color={step.color} kind={step.kind} />
        <span className="truncate font-medium">{row.title}</span>
        <span className="col-start-3 row-span-2 row-start-1 flex">
            {
                if row.working {
                    <span key="ai" className="ai-chip"><AiMark running={True} />
                        Coding
                    </span>
                }
            }
        </span>
        <span
            className="col-start-2 row-start-2 flex items-center gap-2 text-meta text-text-secondary"
        >
            <span className="num">{row.due or "No date"}</span>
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
        aria-label="The Flowline board on a phone with sample tasks: the Building and Ready steps of one project, each under the role that owns it."
        className="lp-shot md:hidden"
    >
        <div
            className="pointer-events-none text-ui leading-[1.45] [--kind-knockout:var(--bg-canvas)]"
        >
            <div
                className="flex h-12 items-center gap-2 px-4 text-section font-semibold"
            ><span className="size-2.5 shrink-0 rounded-[3px] bg-project-1" />
                Storefront
            </div>
            {
                for i in PHONE_STEPS {
                    <div key={SHOT_STEPS[i].name}>
                        <div
                            className="flex h-11 items-center gap-2 border-t px-4 font-semibold"
                        >
                            <StepIcon
                                color={SHOT_STEPS[i].color}
                                kind={SHOT_STEPS[i].kind}
                            />
                            {SHOT_STEPS[i].name}
                            <span
                                className="num text-meta font-normal text-text-tertiary"
                            >{str(SHOT_STEPS[i].count)}</span>
                            <span
                                className="ml-auto truncate text-meta font-normal text-text-secondary"
                            >{SHOT_STEPS[i].owner}</span>
                        </div>
                        {
                            for r in SHOT_ROWS {
                                if r.step == i {
                                    <PhoneRow key={r.title} row={r} />
                                }
                            }
                        }
                    </div>
                }
            }
        </div>
    </div>;
}
