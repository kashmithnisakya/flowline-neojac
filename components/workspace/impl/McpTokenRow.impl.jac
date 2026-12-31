impl McpTokenRow(
    token: AccessTokenView, onRevoke: Callable[[AccessTokenView], any]
) -> JsxElement {
    used = "never used";
    if token.last_used_at {
        used = "last used " + prettyDay(token.last_used_at);
    }
    return <li
        className="flex min-h-11 flex-wrap items-center gap-x-3 gap-y-1 px-4 py-3 not-first:border-t"
    >
        <div className="min-w-0 flex-1 basis-[220px]">
            <p className="truncate text-ui font-medium">{token.name}</p>
            <p className="meta num">
                {"Ends in "
                    + token.last_four
                    + " · made "
                    + prettyDay(token.created_at)
                    + " · "
                    + used}
            </p>
        </div>
        <Badge variant="outline">
            {"Read and write" if token.scope == "write" else "Read only"}
        </Badge>
        <Button
            variant="ghost"
            size="sm"
            className="text-destructive"
            onClick={lambda { onRevoke(token) }}
        >
            Revoke
        </Button>
    </li>;
}
