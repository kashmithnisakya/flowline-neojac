impl WorkspaceMenu(
    orgName: str,
    account: str,
    themeChoice: str,
    mod: str,
    onTheme: Callable[[str], any],
    onSignOut: Callable[[], any],
    top: bool = False,
) -> JsxElement {
    has asked: Ref[any] = Ref();
    name = orgName or "Your workspace";
    tile = <span aria-hidden="true" className={TILE}>{name[:1].upper()}</span>;
    topTrigger = <DropdownMenuTrigger asChild={True}>
        <button
            type="button"
            aria-label={"Workspace menu, " + name}
            className="flex h-8 w-full items-center gap-2 rounded-md px-2 text-left transition-colors hover:bg-bg-hover data-[state=open]:bg-bg-hover"
        >
            {tile}
            <span className="min-w-0 flex-1 truncate text-ui font-semibold">
                {name}
            </span>
            <PageIcon name="chevron" size={14} className="text-text-tertiary" />
        </button>
    </DropdownMenuTrigger>;
    phoneTrigger = <DropdownMenuTrigger asChild={True}>
        <button
            type="button"
            aria-label={"Workspace menu, " + name}
            className="inline-flex size-11 shrink-0 items-center justify-center rounded-md hover:bg-accent"
        >{tile}</button>
    </DropdownMenuTrigger>;
    return <DropdownMenu>
        {topTrigger if top else phoneTrigger}
        <DropdownMenuContent
            align={"start" if top else "end"}
            side="bottom"
            sideOffset={6}
            className="w-60"
            onCloseAutoFocus={lambda (e: any) {
                wanted = str(asked.current or "");
                if wanted {
                    asked.current = "";
                    e.preventDefault();
                    window.setTimeout(lambda { showKeys() if wanted == "keys" else openSettings("", "") }, 0);
                }
            }}
        >
            <DropdownMenuLabel className="flex flex-col gap-0.5 px-2 py-1">
                <span className="truncate text-ui font-semibold">{name}</span>
                <span className="truncate text-meta font-normal text-muted-foreground">
                    {account}
                </span>
            </DropdownMenuLabel>
            <DropdownMenuSeparator />
            <DropdownMenuItem
                className="gap-2 px-2 py-1"
                onSelect={lambda { asked.current = "settings"; }}
            ><PageIcon name="settings" className="text-muted-foreground" />
                Settings
                {
                    if mod {
                        <DropdownMenuShortcut key="key">
                            {mod + ","}
                        </DropdownMenuShortcut>
                    }
                }</DropdownMenuItem>
            <DropdownMenuSub>
                <DropdownMenuSubTrigger className="gap-2 px-2 py-1"><PageIcon
                        name="theme"
                        className="text-muted-foreground"
                    />
                    Appearance
                </DropdownMenuSubTrigger>
                <DropdownMenuSubContent className="w-40">
                    <DropdownMenuRadioGroup value={themeChoice} onValueChange={onTheme}>
                        {
                            for choice in THEME_CHOICES {
                                <DropdownMenuRadioItem
                                    key={choice[0]}
                                    value={choice[0]}
                                    className="px-2 py-1"
                                >{choice[1]}</DropdownMenuRadioItem>
                            }
                        }
                    </DropdownMenuRadioGroup>
                </DropdownMenuSubContent>
            </DropdownMenuSub>
            <DropdownMenuSeparator />
            <HelpItems mod={mod} onKeys={lambda { asked.current = "keys"; }} />
            <DropdownMenuSeparator />
            <DropdownMenuItem
                className="gap-2 px-2 py-1"
                onSelect={lambda { onSignOut() }}
            ><PageIcon
                    name="signout"
                    className="text-muted-foreground"
                />Sign out</DropdownMenuItem>
        </DropdownMenuContent>
    </DropdownMenu>;
}
