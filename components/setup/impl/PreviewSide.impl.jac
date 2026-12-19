impl PreviewSide(org: str, project: str) -> JsxElement {
    return <div
        className="flex min-w-0 flex-none flex-col gap-3 border-b bg-bg-sidebar p-3 @min-[29rem]:w-44 @min-[29rem]:border-r @min-[29rem]:border-b-0"
    >
        <span className="flex h-7 min-w-0 items-center gap-2">
            <Mark size={18} />
            {
                if org {
                    <span key="name" data-preview="org" className="truncate font-semibold">
                        {org}
                    </span>
                } else {
                    <span key="bar" className="h-2 w-24 rounded-sm bg-bg-selected" />
                }
            }
        </span>
        <span className="hidden min-w-0 flex-col gap-1 @min-[29rem]:flex">
            <span className="meta px-2">Projects</span>
            <span className="flex h-7 min-w-0 items-center gap-2 rounded-md bg-bg-selected px-2">
                <ProjectDot i={0} />
                {
                    if project {
                        <span key="name" className="truncate font-medium">{project}</span>
                    } else {
                        <span key="bar" className="h-2 w-20 rounded-sm bg-bg-selected" />
                    }
                }
            </span>
        </span>
    </div>;
}
