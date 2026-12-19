"""The Agents tab: one agent for each role, its switch, what it ran today, and the sheet that edits it."""

import from "sonner" { toast }
import from stdjac { decode }

glob BLANK_DRAFT: dict[str, any] = {
    "id": "",
    "name": "",
    "role_id": "",
    "steps": [],
    "duties": [],
    "prompt": "",
    "rules": "",
    "model": "",
    "commands": [],
    "repo_id": "",
};

def:pub AgentsPanel(onGoKeys: Callable[[], any]) -> JsxElement;
