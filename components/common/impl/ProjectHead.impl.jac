impl ProjectHead(
    projects: list[Project],
    project: str,
    view: str,
    actions: any = None,
    lined: bool = False,
    children: any = None,
) -> JsxElement {
    return <>
        <header
            className={"flex flex-wrap items-center gap-x-5 gap-y-2 max-lg:-mt-3 max-lg:gap-x-1" + ("" if lined else " border-b pb-2.5")}
        >
            <div className="min-w-0 max-lg:hidden">
                <ProjectLine projects={projects} project={project} />
            </div>
            <nav aria-label="Project views" className={TRACK}>
                {
                    for v in VIEWS {
                        <Link
                            key={v["key"]}
                            to={v["to"]}
                            aria-current={"page" if v["key"] == view else None}
                            className={TAB + (TAB_ON if v["key"] == view else TAB_OFF)}
                        >{v["label"]}</Link>
                    }
                }
            </nav>
            {
                if actions {
                    <div key="acts" className="ml-auto flex flex-wrap items-center gap-2">
                        {actions}
                    </div>
                }
            }
        </header>
        {
            if lined {
                <div key="line" className="line-strip">{children}</div>
            }
        }
    </>;
}
