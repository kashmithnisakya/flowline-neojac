"""Settings › GitHub: the App installation, the repositories it reads and the issues
they hold."""

import from "sonner" { toast }
import from "react" { useEffect }
import from "@jac/runtime" { Link }

glob INSTALL_ONCE: dict[str, any] = {"pending": None},
     SYNC_ROUNDS: int = 6,
     LIVE_WINDOW_MINUTES: float = 60.0,
     FIRST_SYNC_MINUTES: float = 10.0;
def shortStamp(iso: str) -> str;

def minutesSince(iso: str) -> float;
def timeAgo(iso: str) -> str;
def repoRows(raw: any) -> list[GhRepoRow];
def:pub GithubSection(
    openNonce: int = 0, syncKey: int = 0, onChanged: Callable[[], any] = None
) -> JsxElement;
