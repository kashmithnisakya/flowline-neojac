impl AiTabs(tab: str, onTab: Callable[[str], any]) -> JsxElement {
    return <div
        role="tablist"
        aria-label="Agents view"
        className="inline-flex h-7 gap-0.5 rounded-[7px] bg-bg-hover p-0.5"
    >
        {
            for t in AI_TABS {
                <button
                    key={t[0]}
                    type="button"
                    role="tab"
                    tabIndex={0}
                    aria-selected={tab == t[0]}
                    className={"h-6 rounded-[5px] px-2.5 text-ui whitespace-nowrap transition-colors " + ("bg-card font-medium text-text-primary ring-1 ring-border" if tab == t[0] else "text-text-secondary hover:text-text-primary")}
                    onClick={lambda { onTab(t[0]) }}
                >{t[1]}</button>
            }
        }
    </div>;
}
