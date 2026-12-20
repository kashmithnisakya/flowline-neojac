impl StepHeader(
    label: str,
    color: str,
    kind: str,
    count: int,
    overdue: int,
    open: bool,
    onToggle: Callable[[], any],
    onAdd: Callable[[], any] | None = None,
    owner: str = "",
    ai: list[str] = [],
    empty: bool = False,
    note: str = "",
) -> JsxElement {
    return <div
        className="step-head material sticky top-[calc(var(--phone-bar)+var(--line-h))] z-20 flex h-9 items-center gap-2 border-b border-border pr-1 pl-2 lg:top-[calc(var(--line-h)+var(--heads-h))]"
    >
        {
            if empty {
                <div key="title" className="flex min-w-0 items-center gap-2 py-1">
                    <span aria-hidden="true" className="w-4 shrink-0" />
                    <StepHeadName
                        label={label}
                        color={color}
                        kind={kind}
                        count={count}
                        note={note}
                    />
                </div>
            } else {
                <button
                    key="title"
                    type="button"
                    aria-expanded={open}
                    onClick={onToggle}
                    className="-mx-1 flex min-w-0 items-center gap-2 rounded-md px-1 py-1 outline-none focus-visible:ring-2 focus-visible:ring-ring"
                >
                    <svg
                        width={16}
                        height={16}
                        viewBox="0 0 16 16"
                        aria-hidden="true"
                        className={"shrink-0 text-text-tertiary transition-transform" + (" rotate-90" if open else "")}
                    >
                        <path
                            d="m6 4 4 4-4 4"
                            fill="none"
                            stroke="currentColor"
                            strokeWidth={1.5}
                            strokeLinecap="round"
                            strokeLinejoin="round"
                        />
                    </svg>
                    <StepHeadName
                        label={label}
                        color={color}
                        kind={kind}
                        count={count}
                        note={note}
                    />
                </button>
            }
        }
        {
            if owner {
                <span
                    key="owner"
                    data-step-owner={owner}
                    className="hidden truncate text-meta text-text-tertiary sm:inline"
                >{"Anyone" if owner == "anyone" else owner}</span>
            }
        }
        {
            if len(ai) > 0 {
                <Link key="ai" to="/ai" className="ai-chip" title="AI runs on this step">
                    <AiMark />
                    {", ".join(ai)}
                </Link>
            }
        }
        {
            if overdue > 0 {
                <span
                    key="late"
                    className="inline-flex items-center gap-1 text-meta font-medium text-danger"
                ><ClockIcon />{str(overdue) + " overdue"}</span>
            }
        }
        <span aria-hidden="true" className="min-w-11 flex-1 lg:hidden" />
        {
            if onAdd {
                <StepAdd key="add" label={label} onAdd={onAdd} />
            }
        }
    </div>;
}
