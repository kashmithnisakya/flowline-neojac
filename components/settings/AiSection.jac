"""Settings › AI: the AI switch, the Anthropic key, the daily token limit, what is sent, and the way to Agents."""

import from "@jac/runtime" { Link }
import from "sonner" { toast }

glob:pub AI_CHANGED: str = "flowline:ai-changed",
         AI_HELP: str = ("Agents run on your own Anthropic key. While AI is off, a task that lands "
             "on a step starts no run. The chat works either way.");

def:pub AiSection(onLeave: Callable[[], any]) -> JsxElement;
