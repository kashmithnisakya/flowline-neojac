"""What a page shows when its data did not arrive: a full panel for a first load, a one-line strip for a refresh."""

def:pub LoadFailed(
    title: str,
    detail: str = "Something went wrong while fetching your workspace. Your data is fine; this is "
        "the connection.",
    onRetry: Callable[[], any] = None,
    retrying: bool = False,
) -> JsxElement;
def:pub StaleDataStrip(
    since: str = "", onRetry: Callable[[], any] = None, retrying: bool = False
) -> JsxElement;
