impl SettingsWindow(
    open: bool,
    section: str,
    ask: str,
    narrow: bool,
    account: str,
    onOpenChange: Callable[[bool], any],
    onSection: Callable[[str], any],
    onAsked: Callable[[], any],
    onSignOut: Callable[[], any],
) -> JsxElement {
    shown = section or ("" if narrow else "general");
    close = lambda { launch(onOpenChange(False)); };
    nav = <SettingsNav
        current={shown}
        phone={narrow}
        onPick={lambda (s: str) { onSection(s) }}
        onClose={close}
    />;
    pane = <SettingsPane
        key={shown}
        section={shown}
        ask={ask}
        account={account}
        onAsked={onAsked}
        onSignOut={onSignOut}
    />;
    body: any = <>
        {nav}
        <div className="min-h-0 overflow-y-auto px-6 py-6">{pane}</div>
    </>;
    if narrow {
        body = <>
            <div className="flex h-12 shrink-0 items-center gap-1 border-b px-1">
                {
                    if shown {
                        <button
                            key="back"
                            type="button"
                            className="inline-flex h-11 items-center gap-0.5 rounded-md pr-3 pl-1 text-reading text-text-primary"
                            onClick={lambda { onSection(""); }}
                        ><PageIcon name="back" size={20} />More</button>
                    }
                }
                <span
                    className="min-w-0 flex-1 truncate px-2 text-section font-semibold"
                >{"" if shown else "More"}</span>
                <button
                    type="button"
                    className="inline-flex h-11 items-center rounded-md px-3 text-reading font-semibold"
                    onClick={close}
                >Done</button>
            </div>
            <div className="min-h-0 flex-1 overflow-y-auto px-4 py-4">
                {pane if shown else nav}
            </div>
        </>;
    }
    return <Dialog
        open={open}
        onOpenChange={lambda (o: bool) { launch(onOpenChange(o)); }}
    >
        <DialogContent
            showCloseButton={False}
            aria-describedby={None}
            data-settings="window"
            data-section={shown}
            className={PHONE if narrow else WINDOW}
        >
            <DialogTitle className="sr-only">
                {"More" if narrow else "Settings"}
            </DialogTitle>
            {body}
        </DialogContent>
    </Dialog>;
}
