impl SectionPanel(
    section: str,
    title: str,
    help: str = "",
    count: str = "",
    actions: any = None,
    flush: bool = False,
    apart: bool = False,
    children: any = None,
) -> JsxElement {
    heading = "section-title-" + section;
    return <section
        id={"section-" + section}
        aria-labelledby={heading}
        className="scroll-mt-[calc(var(--phone-bar)+60px)] md:scroll-mt-[calc(var(--phone-bar)+1rem)] lg:scroll-mt-6"
    >
        <SectionHeader
            id={heading}
            title={title}
            help={help}
            count={count}
            actions={actions}
        />
        <div
            className={"flex flex-col gap-3" if apart else ("surface bg-bg-elevated " + (FLUSH if flush else ""))}
        >{children}</div>
    </section>;
}
