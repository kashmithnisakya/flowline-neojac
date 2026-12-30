impl SetupStepper(at: str) -> JsxElement {
    now = [s[0] for s in SETUP_STEPS].index(at);
    return <ol
        aria-label="Setup"
        className="flex flex-wrap items-center gap-x-4 gap-y-2"
    >
        {[
            <li
                key={s[0]}
                data-setup-stage={s[0]}
                aria-current={"step" if i == now else None}
                className={"flex items-center gap-2 text-ui " + ("font-medium text-text-primary" if i == now else "text-text-secondary")}
            >
                <span
                    aria-hidden="true"
                    className={"num grid size-5 shrink-0 place-items-center rounded-full text-meta " + ("bg-text-primary text-bg-elevated" if i <= now else "border border-border-strong")}
                >{"✓" if i < now else str(i + 1)}</span>
                <span className={"" if i == now else "max-sm:sr-only"}>{s[1]}</span>
                <span className="sr-only">{", done" if i < now else ""}</span>
            </li>
            for (i, s) in enumerate(SETUP_STEPS)
        ]}
    </ol>;
}
