impl ShotCells(row: ShotRow) -> JsxElement {
    step = SHOT_STEPS[row.step];
    return <div
        className="grid h-11 grid-cols-[16px_minmax(0,1fr)_56px_56px_88px] items-center gap-3 border-t border-border-subtle px-4"
    >
        <StepIcon color={step.color} kind={step.kind} />
        <span className="truncate font-medium">{row.title}</span>
        <span className="num text-meta text-text-secondary">{row.due}</span>
        <span className="num text-meta text-text-tertiary">{row.gh}</span>
        <span className="flex">
            {
                if row.working {
                    <span key="ai" className="ai-chip"><AiMark running={True} />
                        Coding
                    </span>
                }
            }
        </span>
    </div>;
}

impl BoardShot -> JsxElement {
    return <div
        role="img"
        aria-label="The Flowline board with sample tasks: five of the line's steps with their counts, then three steps' tasks under the role that owns each step, one being coded by that role's agent."
        className="lp-board max-md:hidden"
    >
        <div
            className="pointer-events-none text-ui [--kind-knockout:var(--bg-elevated)]"
        >
            <div className="grid grid-cols-5 gap-2 p-3">
                {
                    for s in SHOT_STEPS {
                        <span
                            key={s.name}
                            className="flex h-8 min-w-0 items-center justify-between gap-2 rounded-md border px-2 text-text-secondary"
                        >
                            <span className="truncate">{s.name}</span>
                            <span className="num font-semibold text-foreground">
                                {str(s.count)}
                            </span>
                        </span>
                    }
                }
            </div>
            {
                for i in BOARD_STEPS {
                    <div key={SHOT_STEPS[i].name}>
                        <div className="flex h-9 items-center gap-2 border-t px-4">
                            <StepIcon
                                color={SHOT_STEPS[i].color}
                                kind={SHOT_STEPS[i].kind}
                            />
                            <span className="font-semibold">{SHOT_STEPS[i].name}</span>
                            <span className="num text-meta text-text-tertiary">
                                {str(SHOT_STEPS[i].count)}
                            </span>
                            <span className="text-meta text-text-secondary">
                                {SHOT_STEPS[i].owner}
                            </span>
                        </div>
                        {
                            for r in SHOT_ROWS {
                                if r.step == i {
                                    <ShotCells key={r.title} row={r} />
                                }
                            }
                        }
                    </div>
                }
            }
        </div>
    </div>;
}
