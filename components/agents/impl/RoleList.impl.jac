impl RoleList(
    agents: list[AgentView],
    steps: list[StepView],
    picked: str,
    unsaved: list[str],
    caption: str,
    main: str,
    keys: AiKeys | None,
    onPick: Callable[[str], any],
) -> JsxElement {
    return <>
        <p
            data-agents-caption="true"
            className="flex min-h-12 items-center border-b px-4 py-3 text-meta text-pretty text-text-secondary"
        >{caption}</p>
        <ul aria-label="Roles" className="divide-y">
            {
                for a in agents {
                    <li
                        key={a.id}
                        data-agent-row={a.id}
                        className={"flex cursor-pointer flex-col gap-1 px-4 py-3 transition-colors duration-150 " + ("@min-[44rem]:bg-bg-selected" if a.id == picked else "hover:bg-bg-hover")}
                        onClick={lambda { onPick(a.id) }}
                    >
                        <div className="flex min-h-6 items-center gap-2">
                            <button
                                type="button"
                                id={"role-" + a.id}
                                tabIndex={0}
                                aria-current={"true" if a.id == picked else None}
                                className="flex min-w-0 text-left text-reading font-semibold"
                            ><span className="truncate">{a.name}</span></button>
                        </div>
                        <div
                            className="flex min-h-6 items-center gap-2 text-meta text-text-secondary"
                        >
                            <ul
                                aria-label="Its steps"
                                className="mr-auto flex min-w-0 flex-wrap gap-x-4 gap-y-1"
                            >
                                {
                                    for s in stepsOf(a, steps) {
                                        <li
                                            key={s.id}
                                            className="flex items-center gap-1"
                                        >
                                            <StepIcon color={s.color} kind={s.kind} />
                                            {s.name}
                                        </li>
                                    }
                                }
                            </ul>
                            {
                                if a.working > 0 {
                                    <span
                                        key="chip"
                                        className="ai-chip shrink-0"
                                    ><AiMark running={True} />
                                    Working
                                </span>
                                }
                            }
                            {
                                if a.id in unsaved {
                                    <span
                                        key="unsaved"
                                        data-unsaved="true"
                                        className="shrink-0"
                                    >
                                    Unsaved
                                </span>
                                }
                            }
                            <span className="text-text-tertiary @min-[44rem]:hidden">
                                <Chevron facing="right" />
                            </span>
                        </div>
                        {
                            if a.runner != main {
                                <RoleAgent
                                    key="own"
                                    runner={a.runner}
                                    trouble={keyTrouble(keys, a.runner)}
                                />
                            }
                        }
                    </li>
                }
            }
        </ul>
    </>;
}
