glob:pub TOKEN_SCOPES: list[list[str]] = [["read", "Read only"], ["write", "Read and write"]];

def:pub McpTokenDialog(
    open: bool,
    name: str,
    scope: str,
    made: str,
    address: str,
    busy: bool,
    onName: Callable[[str], any],
    onScope: Callable[[str], any],
    onCreate: Callable[[], any],
    onOpenChange: Callable[[bool], any],
) -> JsxElement;
