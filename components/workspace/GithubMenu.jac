"""The connection's overflow menu: read every issue again, and disconnect."""

def:pub GithubMenu(
    syncing: bool, onResync: Callable[[], any], onDisconnect: Callable[[], any]
) -> JsxElement;
