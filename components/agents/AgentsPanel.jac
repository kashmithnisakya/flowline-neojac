"""The Agents view: the roles, and beside them the picked one's skill file, or one of the two where it is narrow."""

import from "sonner" { toast }

glob DRAFTS: dict[str, str] = {};

def focusSoon(id: str, tries: int = 10);

def:pub AgentsPanel(
    agents: list[AgentView],
    loading: bool,
    failKind: str,
    caption: str,
    main: str,
    keys: AiKeys | None,
    onReload: Callable[[], any],
    onChoose: Callable[[str], any],
) -> JsxElement;
