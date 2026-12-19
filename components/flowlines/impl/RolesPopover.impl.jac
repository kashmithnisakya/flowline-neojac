impl RolesPopover(roles: list[dict[str, any]]) -> JsxElement {
    return <Popover>
        <PopoverTrigger
            className="ml-auto inline-flex h-6 max-lg:h-7 items-center gap-1.5 rounded-sm px-1.5 text-meta text-text-secondary transition-colors hover:bg-bg-hover hover:text-text-primary focus-visible:outline-2 focus-visible:outline-ring"
        >
                Roles
                <span className="num text-meta">{str(len(roles))}</span></PopoverTrigger>
        <PopoverContent align="end" collisionPadding={16} className="w-72 gap-2.5 p-3">
            <div className="flex items-baseline justify-between gap-2">
                <h2 className="text-ui font-semibold">Roles</h2>
                <a
                    href="/workspace?tab=roles"
                    className="text-meta text-text-secondary underline-offset-2 hover:text-text-primary hover:underline"
                >
                        Manage roles
                    </a>
            </div>
            {
                if len(roles) == 0 {
                    <p key="none" className="text-ui text-text-secondary">
                        No roles yet. A role says who holds a step.
                    </p>
                } else {
                    <ul key="roles" className="flex flex-col gap-2">
                        {
                            for rl in roles {
                                <li key={rl["id"]} className="flex min-w-0 flex-col">
                                    <span
                                        className="flex min-w-0 items-center gap-1.5 text-ui font-medium"
                                    >
                                        <span
                                            className={"step-swatch " + rl["dot"]}
                                            aria-hidden="true"
                                        />
                                        <span className="truncate">{rl["name"]}</span>
                                    </span>
                                    <span
                                        className={"pl-4 text-meta " + ("text-warning" if rl["none"] else "text-text-secondary")}
                                    >{rl["holders"]}</span>
                                </li>
                            }
                        }
                    </ul>
                }
            }
        </PopoverContent>
    </Popover>;
}
