"""The Settings window: every setting in one modal, its sections listed beside the open
one (a full sheet on a phone)."""

glob WINDOW: str = "grid h-[min(720px,calc(100dvh-4rem))] w-[calc(100%-2rem)] "
         "max-w-[880px] grid-cols-[200px_minmax(0,1fr)] gap-0 overflow-hidden p-0 "
         "sm:max-w-[880px]",
     PHONE: str = "top-0 left-0 flex h-dvh max-h-dvh w-full max-w-none translate-x-0 "
         "translate-y-0 flex-col gap-0 overflow-hidden rounded-none p-0 ring-0 "
         "sm:max-w-none";

def:pub SettingsWindow(
    open: bool,
    section: str,
    ask: str,
    narrow: bool,
    account: str,
    onOpenChange: Callable[[bool], any],
    onSection: Callable[[str], any],
    onAsked: Callable[[], any],
    onSignOut: Callable[[], any],
) -> JsxElement;
