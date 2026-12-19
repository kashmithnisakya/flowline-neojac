impl BoardShot -> JsxElement {
    return <div
        role="img"
        aria-label="The Flowline board with sample tasks: five of the line's steps with their counts, then tasks each with the role that owns its step, one being worked by that role's agent."
        className="lp-board max-md:hidden"
    >
        <div className="pointer-events-none text-ui [--kind-knockout:var(--bg-elevated)]">
            <div className="grid grid-cols-5 gap-2 border-b p-3">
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
                for r in SHOT_ROWS {
                    <div
                        key={r.title}
                        className="grid h-11 grid-cols-[16px_minmax(0,1fr)_minmax(0,auto)_56px] items-center gap-3 border-b border-border-subtle px-4 last:border-b-0"
                    >
                        <StepIcon color={SHOT_STEPS[r.step].color} kind={SHOT_STEPS[r.step].kind} />
                        <span className="truncate font-medium">{r.title}</span>
                        <span className="flex min-w-0 justify-end">
                            {
                                if r.role {
                                    <RoleChip key="role" role={r.role} working={r.working} />
                                }
                            }
                        </span>
                        <span className="num text-right text-meta text-text-secondary">{r.gh}</span>
                    </div>
                }
            }
        </div>
    </div>;
}
