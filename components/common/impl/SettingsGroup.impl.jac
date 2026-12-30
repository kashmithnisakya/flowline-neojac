impl SettingsGroup(
    title: str, group: str, detail: str = "", children: any = None
) -> JsxElement {
    return <section
        data-settings-group={group}
        aria-labelledby={"group-" + group}
        className="flex min-w-0 flex-col gap-2"
    >
        <h2 id={"group-" + group} className="text-ui font-semibold">
            {title}
            {
                if detail {
                    <span key="detail" className="num font-normal text-text-secondary">
                        {" · " + detail}
                    </span>
                }
            }
        </h2>
        <div className="surface">{children}</div>
    </section>;
}
