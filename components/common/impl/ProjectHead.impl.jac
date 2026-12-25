impl ProjectHead(
    projects: list[Project],
    project: str,
    view: str,
    actions: any = None,
    lined: bool = False,
    children: any = None,
    tools: any = None,
) -> JsxElement {
    return <>
        <header
            className={"project-head flex flex-wrap items-center gap-x-4 gap-y-2 max-lg:-mt-3 max-lg:gap-x-1" + ("" if lined else " border-b pb-2.5")}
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
                if tools {
                    <div
                        key="tools"
                        data-head-tools="true"
                        className="flex min-w-0 flex-1 items-center gap-2 max-md:hidden"
                    >{tools}</div>
                }
            }
            <div
                className={"ml-auto flex flex-wrap items-center gap-2" + ("" if actions else " max-lg:hidden")}
            >{actions}<ChatButton /></div>
        </header>
        {
            if lined {
                <div key="line" className="line-strip">{children}</div>
            }
        }
    </>;
}
