impl SetupBar(orgName: str, account: str, onSignOut: Callable[[], any]) -> JsxElement {
    return <header className="sticky top-0 z-40 h-12 border-b bg-card">
        <div className="flex h-full items-center gap-2 px-4 sm:px-6">
            <Mark />
            <span className="max-w-1/2 shrink-0 truncate text-reading font-semibold">
                {orgName or "flowline"}
            </span>
            {
                if "@" in account {
                    <span
                        key="account"
                        data-setup-account="true"
                        className="ml-auto min-w-0 truncate text-ui text-text-secondary"
                    >{account}</span>
                }
            }
            <button
                type="button"
                className={("" if "@" in account else "ml-auto ") + "inline-flex h-8 shrink-0 items-center gap-2 rounded-md px-3 text-ui font-medium text-muted-foreground transition-colors hover:bg-accent hover:text-foreground"}
                onClick={onSignOut}
            ><PageIcon name="signout" />
                    Sign out
                </button>
        </div>
    </header>;
}
