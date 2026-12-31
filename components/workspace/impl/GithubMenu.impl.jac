impl GithubMenu(
    syncing: bool, onResync: Callable[[], any], onDisconnect: Callable[[], any]
) -> JsxElement {
    has asked: Ref[any] = Ref(False);

    def openAsked(e: any) {
        if asked.current {
            asked.current = False;
            e.preventDefault();
            window.setTimeout(lambda { onDisconnect() }, 0);
        }
    }
    return <DropdownMenu modal={False}>
        <DropdownMenuTrigger asChild={True}>
            <Button
                variant="ghost"
                size="icon-sm"
                aria-label="More for this connection"
                className="text-text-secondary hover:text-foreground aria-expanded:text-foreground"
            ><IconMore /></Button>
        </DropdownMenuTrigger>
        <DropdownMenuContent
            align="end"
            className="w-60 p-1"
            onCloseAutoFocus={openAsked}
        >
            <DropdownMenuItem
                className="flex-col items-start gap-0 px-2 py-2 text-ui"
                disabled={syncing}
                onSelect={lambda { onResync() }}
            >
                <span className="font-medium">Re-sync history</span>
                <span
                    className="text-meta text-text-secondary"
                >Reads every issue again</span>
            </DropdownMenuItem>
            <DropdownMenuSeparator />
            <DropdownMenuItem
                variant="destructive"
                className="px-2 py-2 text-ui font-medium"
                onSelect={lambda { asked.current = True; }}
            >Disconnect</DropdownMenuItem>
        </DropdownMenuContent>
    </DropdownMenu>;
}
