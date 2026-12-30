impl Rail(side: bool, last: bool) -> JsxElement {
    return <span aria-hidden="true" className="contents">
        {
            if not last {
                <span
                    key="on"
                    data-setup-rail="on"
                    className={"absolute left-[7px] w-px bg-border-strong " + ("top-2 h-8" if side else "top-6 h-4")}
                />
            }
        }
        {
            if side {
                <span
                    key="branch"
                    data-setup-rail="branch"
                    className="absolute top-4 left-[7px] h-px w-3 bg-border-strong"
                />
            }
        }
    </span>;
}

impl SetupSteps(steps: list[StepView]) -> JsxElement {
    hosts = sideHosts(steps, [s.id for s in steps]);
    asides = [s for s in steps if s.id in hosts];
    line = str(len(steps))
        + " steps, from "
        + steps[0].name
        + " to "
        + steps[-1].name
        + ".";
    for s in asides {
        line = line
            + " Big changes go from "
            + hosts[s.id]
            + " to "
            + s.name
            + " and back.";
    }
    return <section
        aria-labelledby="setup-line"
        className="flex min-w-0 flex-col gap-3 border-t bg-muted p-4 sm:p-8 md:border-t-0 md:border-l"
    >
        <div className="flex flex-wrap items-center justify-between gap-x-3">
            <h2 id="setup-line" className="text-ui font-semibold">Your flow line</h2>
            <SetByFlowline />
        </div>
        <ol data-setup-steps="true" aria-labelledby="setup-line">
            {
                for (i, s) in enumerate(steps) {
                    <li
                        key={s.id}
                        data-setup-step={s.name}
                        data-setup-host={hosts[s.id] if s.id in hosts else None}
                        className={"relative flex h-8 items-center gap-2 text-ui " + ("pl-6" if s.id in hosts else "")}
                    >
                        <Rail side={s.id in hosts} last={i == len(steps) - 1} />
                        <StepIcon color={s.color} kind={s.kind} size={14} />
                        <span
                            data-setup-name="true"
                            className="font-medium whitespace-nowrap"
                        >{s.name}</span>
                        <span
                            data-setup-owner="true"
                            className="ml-auto min-w-0 truncate text-meta text-text-secondary"
                        >{s.owner}</span>
                    </li>
                }
            }
        </ol>
        <p className="text-meta text-text-secondary">{line}</p>
        <p className="text-meta text-text-secondary">
                Skip any step. What you skip waits in Getting started.
            </p>
    </section>;
}
