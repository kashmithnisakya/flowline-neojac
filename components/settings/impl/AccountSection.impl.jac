impl AccountSection(account: str, onSignOut: Callable[[], any]) -> JsxElement {
    return <SectionPanel
        section="account"
        title="Account"
        help="The account you are signed in with in this browser."
    >
        <div>
            <SettingRow label="Signed in as">
                <span className="block max-w-[320px] truncate text-ui text-text-secondary">
                    {account or "This account"}
                </span>
            </SettingRow>
            <SettingRow label="Sign out" hint="Ends the session in this browser.">
                <Button
                    variant="outline"
                    size="sm"
                    onClick={lambda { launch(onSignOut()); }}
                ><PageIcon name="signout" />Sign out
                </Button>
            </SettingRow>
        </div>
    </SectionPanel>;
}
