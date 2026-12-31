"""The Settings window's list of sections in their three groups: a column on a computer,
grouped rows on a phone."""

glob ROW: str = "flex min-h-11 w-full items-center gap-3 px-4 text-left text-reading "
    "transition-colors hover:bg-bg-hover";

def:pub SettingsNav(
    current: str, phone: bool, onPick: Callable[[str], any], onClose: Callable[[], any]
) -> JsxElement;
