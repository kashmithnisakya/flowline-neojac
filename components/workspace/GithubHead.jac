"""The GitHub group's first row while connected: the account, how live it is, and the actions on the connection."""

def:pub GithubConnNote(
    avatar: str, login: str, liveNow: bool, lastEventAgo: str, syncLine: str, stamps: str
) -> JsxElement;

def:pub GithubConnActions(
    syncing: bool,
    onSync: Callable[[], any],
    onResync: Callable[[], any],
    onDisconnect: Callable[[], any],
) -> JsxElement;

def:pub GithubConnBar(note: any = None, actions: any = None) -> JsxElement;
