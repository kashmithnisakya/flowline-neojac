impl RolesHeads(className: str = "") -> JsxElement {
    return <div
        className={"hidden grid-cols-[minmax(0,18rem)_minmax(0,1fr)_8rem] items-center gap-x-4 border-b px-3 py-2 text-meta text-muted-foreground " + className}
    ><span>Role</span><span>Owns</span><span>Agent</span></div>;
}

impl RolesFrame -> JsxElement {
    return <div key="sk" aria-busy="true">
        <RolesHeads className="md:grid" />
        <ul className="divide-y">
            {
                for i in [0, 1, 2, 3] {
                    <li key={"r" + str(i)} className="px-3 py-2">
                        <div className={ROLE_GRID}>
                            <div className="min-w-0">
                                <div className="flex h-5 items-center">
                                    <Skeleton
                                        className={"h-3.5 " + ("w-24" if i % 2 else "w-32")}
                                    />
                                </div>
                                <div className="flex h-4 items-center">
                                    <Skeleton className="h-3 w-40" />
                                </div>
                            </div>
                            <div className="min-w-0">
                                <Skeleton className="h-3 w-28" />
                            </div>
                            <div className="min-w-0">
                                <Skeleton className="h-3 w-16" />
                            </div>
                        </div>
                    </li>
                }
            }
        </ul>
    </div>;
}
