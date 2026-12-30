impl showKeys {
    w: any = window;
    w.dispatchEvent(new(w.CustomEvent, "flowline:keys", {"detail": {}}));
}

impl HelpItems(mod: str, onKeys: Callable[[], any]) -> JsxElement {
    return <>
        <DropdownMenuItem asChild={True} className="gap-2 px-2 py-1">
            <a
                href={DOCS_URL}
                target="_blank"
                rel="noreferrer"
                data-menu-help="docs"
            ><PageIcon name="help" className="text-muted-foreground" />
                Help and docs
                <DropdownMenuShortcut>↗</DropdownMenuShortcut></a>
        </DropdownMenuItem>
        {
            if mod {
                <DropdownMenuItem
                    key="keys"
                    className="gap-2 px-2 py-1"
                    data-menu-help="keys"
                    onSelect={lambda { onKeys() }}
                ><PageIcon name="keys" className="text-muted-foreground" />
                    Keyboard shortcuts
                    <DropdownMenuShortcut>?</DropdownMenuShortcut></DropdownMenuItem>
            }
        }
        <DropdownMenuItem asChild={True} className="gap-2 px-2 py-1">
            <a
                href={RELEASES_URL + "/tag/v" + APP_VERSION}
                target="_blank"
                rel="noreferrer"
                data-menu-help="news"
            ><PageIcon name="news" className="text-muted-foreground" />
                What's new
                <DropdownMenuShortcut className="num">
                    {"v" + APP_VERSION}
                </DropdownMenuShortcut></a>
        </DropdownMenuItem>
    </>;
}
