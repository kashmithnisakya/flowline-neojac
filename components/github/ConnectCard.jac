"""The disconnected GitHub state: what connecting gives, what the App may touch, and the button that starts it."""

glob PERMISSIONS: list[list[str]] = [
    ["read", "Read issues and pull requests in the repositories you pick"],
    ["read", "Receive events when they change, so cards stay current"],
    ["write", "Write to an issue only when you create, close or reopen one from a task"],
    ["write", "Add or take off a step's label, where a repository has label sync on"],
];

def:pub ConnectCard(starting: bool, missing: list[str], onInstall: Callable[[], any]) -> JsxElement;
