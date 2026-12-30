impl Sidebar(
    path: str,
    orgName: str,
    account: str,
    themeChoice: str,
    mod: str,
    settingsOpen: bool,
    onSearch: Callable[[], any],
    onTheme: Callable[[str], any],
    onSignOut: Callable[[], any],
) -> JsxElement {
    return <aside
        aria-label="Navigation"
        className="sticky top-0 hidden h-dvh w-56 shrink-0 flex-col gap-1 border-r border-sidebar-border material-sidebar px-3 pt-3 pb-3 lg:flex"
    >
        <WorkspaceMenu
            orgName={orgName}
            account={account}
            themeChoice={themeChoice}
            mod={mod}
            onTheme={onTheme}
            onSignOut={onSignOut}
            top={True}
        />
        <button
            type="button"
            title={keyHint("Search or jump", "mod+K")}
            onClick={onSearch}
            className="mt-2 mb-3 flex h-7 items-center gap-2 rounded-md px-2 text-ui text-text-tertiary transition-colors hover:bg-bg-hover hover:text-text-primary"
        >
            <PageIcon name="search" />
            <span className="flex-1 text-left">Search</span>
            <span className="kbd">{mod + "K"}</span>
        </button>
        <nav aria-label="Pages" className="flex flex-col gap-0.5">
            <SidebarLink page={OVERVIEW} path={path} />
            <SidebarAi path={path} />
        </nav>
        <div className="mt-3 min-h-0 shrink overflow-y-auto">
            <SidebarProjects path={path} />
        </div>
        <div className="flex-1" />
        <GettingStarted path={path} />
        <button
            type="button"
            data-settings-open="true"
            aria-haspopup="dialog"
            aria-expanded={settingsOpen}
            title={keyHint("Settings", "mod+,")}
            onClick={lambda { openSettings("", ""); }}
            className={ITEM + (ITEM_ON if settingsOpen else ITEM_OFF)}
        >
            <PageIcon name="settings" />
            <span className="flex-1">Settings</span>
            <span className="kbd">{mod + ","}</span>
        </button>
    </aside>;
}
