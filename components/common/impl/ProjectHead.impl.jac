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
            className={"flex flex-wrap items-center gap-x-5 gap-y-2" + ("" if lined else " border-b pb-2.5")}
        >
            <ProjectLine projects={projects} project={project} />
            <nav aria-label="Project views" className="flex gap-0.5">
                {
                    for v in VIEWS {
                        <Link
                            key={v["key"]}
                            to={v["to"]}
                            aria-current={"page" if v["key"] == view else None}
                            className={"inline-flex h-[30px] items-center rounded-md px-2.5 text-[13px] transition-colors " + ("bg-bg-selected font-medium text-text-primary" if v["key"] == view else "text-text-secondary hover:bg-bg-hover hover:text-text-primary")}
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
