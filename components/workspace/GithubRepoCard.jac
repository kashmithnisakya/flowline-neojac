"""One repository in the GitHub section: a card that folds, its switches grouped by
which side they change."""

obj RepoFlip {
    has key: str,
        title: str,
        detail: str,
        on: bool;
}

def flipsIn(repo: RepoView, startStep: str) -> list[RepoFlip];

def flipsOut(repo: RepoView) -> list[RepoFlip];

def howMany(flips: list[RepoFlip]) -> str;

def FlipGroup(
    title: str,
    note: str,
    repo: RepoView,
    flips: list[RepoFlip],
    onFlip: Callable[[str, str, bool], any],
) -> JsxElement;

def:pub GithubRepoCard(
    repo: RepoView,
    startStep: str,
    startOpen: bool,
    onOpen: Callable[[str], any],
    onFlip: Callable[[str, str, bool], any],
) -> JsxElement;
