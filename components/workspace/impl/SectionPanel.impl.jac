impl SectionPanel(
    section: str,
    title: str,
    count: str = "",
    note: any = None,
    actions: any = None,
    flush: bool = False,
    children: any = None,
) -> JsxElement {
    heading = "section-title-" + section;
    return <section
        id={"section-" + section}
        aria-labelledby={heading}
        className="surface scroll-mt-[calc(var(--phone-bar)+60px)] md:scroll-mt-[calc(var(--phone-bar)+1rem)] lg:scroll-mt-6"
    >
        <SectionHeader id={heading} title={title} count={count} note={note} actions={actions} />
        <div className={FLUSH if flush else ""}>{children}</div>
    </section>;
}
