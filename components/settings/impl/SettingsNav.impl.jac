impl SettingsNav(
    current: str, phone: bool, onPick: Callable[[str], any], onClose: Callable[[], any]
) -> JsxElement {
    live = [p for p in cachedProjects() if p.active];
    counts: dict[str, str] = {"projects": str(len(live)) if len(live) > 0 else ""};
    if phone {
        return <nav aria-label="Settings sections" className="flex flex-col gap-6">
            <div className="surface bg-bg-elevated">
                <Link to="/ai" className={ROW}>
                    <AiMark />
                    <span className="flex-1">Agents</span>
                    <PageIcon name="forward" className="text-text-tertiary" />
                </Link>
            </div>
            {
                for g in SETTINGS_GROUPS {
                    <section key={g[0]} aria-label={g[1]}>
                        <h3
                            className="px-4 pb-2 text-meta font-medium text-text-tertiary"
                        >{g[1]}</h3>
                        <div className="surface divide-y bg-bg-elevated">
                            {
                                for s in [
                                    x
                                    for x in SETTINGS_SECTIONS
                                    if x[2] == g[0]
                                ] {
                                    <button
                                        key={s[0]}
                                        type="button"
                                        tabIndex={0}
                                        data-settings-item={s[0]}
                                        className={ROW}
                                        onClick={lambda { onPick(s[0]) }}
                                    >
                                        <span className="flex-1">{s[1]}</span>
                                        <span
                                            className="num text-ui text-text-tertiary"
                                        >{counts.get(s[0], "")}</span>
                                        <PageIcon
                                            name="forward"
                                            className="text-text-tertiary"
                                        />
                                    </button>
                                }
                            }
                        </div>
                    </section>
                }
            }
        </nav>;
    }
    return <nav
        aria-label="Settings sections"
        className="flex min-h-0 flex-col gap-px overflow-y-auto border-r border-sidebar-border bg-sidebar px-2 pt-2 pb-3"
    >
        <button
            type="button"
            aria-label="Close settings"
            title="Close (Esc)"
            className="mb-1 inline-flex size-7 items-center justify-center rounded-md text-text-tertiary hover:bg-bg-hover hover:text-text-primary"
            onClick={lambda { onClose(); }}
        ><PageIcon name="close" size={14} /></button>
        {
            for g in SETTINGS_GROUPS {
                <div
                    key={g[0]}
                    role="group"
                    aria-label={g[1]}
                    className="flex flex-col gap-px"
                >
                    <h3
                        className="px-2 pt-3 pb-1 text-meta font-medium text-text-tertiary"
                    >{g[1]}</h3>
                    {
                        for s in [x for x in SETTINGS_SECTIONS if x[2] == g[0]] {
                            <button
                                key={s[0]}
                                type="button"
                                data-settings-item={s[0]}
                                tabIndex={0}
                                aria-current={"page" if s[0] == current else None}
                                className={ITEM + "max-lg:h-11 " + (ITEM_ON if s[0] == current else ITEM_OFF)}
                                onClick={lambda { onPick(s[0]) }}
                            >
                                <span className="min-w-0 flex-1 truncate">{s[1]}</span>
                                <span className="num text-meta text-text-tertiary">
                                    {counts.get(s[0], "")}
                                </span>
                            </button>
                        }
                    }
                </div>
            }
        }
    </nav>;
}
