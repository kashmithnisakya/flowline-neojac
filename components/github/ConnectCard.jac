"""The disconnected GitHub state: what connecting gives, what the App may touch, and the button that starts it."""

def:pub ConnectCard(
    starting: bool, missing: list[str], coding: bool, onInstall: Callable[[], any]
) -> JsxElement;
