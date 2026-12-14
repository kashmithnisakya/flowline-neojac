"""The Agents tab of the AI page: every agent, with the dialog that creates and edits one."""

import from "@jac/runtime" { navigate }
import from "sonner" { toast }

def:pub AgentsPanel(onGoKeys: Callable[[], any]) -> JsxElement;
