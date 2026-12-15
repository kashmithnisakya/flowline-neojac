"""The board's saved filter sets: a menu that names what is on screen, switches sets, and saves, renames or deletes one."""

import from "sonner" { toast }
import from stdjac { decode }

glob NAME_MAX: int = 60;

def Bookmark(filled: bool) -> JsxElement;

def Chevron -> JsxElement;

def:pub FilterSetMenu(
    sets: list[FilterSetView],
    activeId: str,
    filters: dict[str, str],
    members: list[MemberView],
    onApply: Callable[[FilterSetView], any],
    onAll: Callable[[], any],
    onSaved: Callable[[FilterSetView], any],
    onDeleted: Callable[[str], any],
    loading: bool = False,
    lastName: str = "",
) -> JsxElement;
