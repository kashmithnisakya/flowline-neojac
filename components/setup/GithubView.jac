"""What setup's GitHub step shows: connect, the repositories to pick from, or the one
linked, with its buttons."""

def:pub GithubView(
    at: dict[str, any],
    onPick: Callable[[str], any],
    onBring: Callable[[bool], any],
    onConnect: Callable[[], any],
    onLink: Callable[[], any],
    onNext: Callable[[], any],
    onBack: Callable[[], any],
) -> JsxElement;
