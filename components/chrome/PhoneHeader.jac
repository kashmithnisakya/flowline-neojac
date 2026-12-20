"""The phone header below lg: the mark, the current page's name, search and the workspace menu."""

import from "@jac/runtime" { Link }
import from "react" { useEffect }

glob BUTTON: str = "inline-flex size-11 shrink-0 items-center justify-center rounded-full "
    "text-muted-foreground hover:bg-accent hover:text-foreground";

def askNewTask;

def titleGone -> bool;

def:pub PhoneHeader(
    path: str,
    title: str,
    orgName: str,
    account: str,
    themeChoice: str,
    onSearch: Callable[[], any],
    onTheme: Callable[[str], any],
    onSignOut: Callable[[], any],
) -> JsxElement;
