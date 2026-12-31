"""What a page shows when its data did not arrive: a full panel for a first load, a
one-line strip for a refresh."""

glob PANEL: str = "flex flex-col items-center gap-4 rounded-xl border px-6 py-12 "
         "text-center animate-in fade-in slide-in-from-top-1",
     PANEL_ERROR: str = "border-destructive/40 bg-destructive/5",
     PANEL_OFFLINE: str = "border-warning/40 bg-warning/10";

async def leaveIfSignedOut;
def recovering(kind: str, onRetry: any) -> Callable[[], None];
def useRecovery(kind: str, onRetry: any) -> bool;
def FailureActions(
    kind: str, onRetry: any, retrying: bool, outHref: str, outLabel: str
) -> JsxElement;

def PlainFailed(
    title: str, kind: str, onRetry: any, retrying: bool, offline: bool
) -> JsxElement;

def:pub LoadFailed(
    title: str,
    kind: str = "server",
    detail: str = "",
    onRetry: Callable[[], any] = None,
    retrying: bool = False,
    outHref: str = "/board",
    outLabel: str = "Open the board",
    plain: bool = False,
) -> JsxElement;
def:pub StaleDataStrip(
    since: str = "",
    kind: str = "server",
    onRetry: Callable[[], any] = None,
    retrying: bool = False,
    title: str = "Could not refresh.",
) -> JsxElement;
