"""The skill file's menu: put a Markdown file in its place, download it, or go back to Flowline's version."""

import from "sonner" { toast }

def:pub SkillMenu(agent: AgentView, onReplace: Callable[[str], any]) -> JsxElement;
