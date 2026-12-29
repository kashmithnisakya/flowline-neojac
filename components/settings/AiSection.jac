"""Settings › AI: a key for each coding agent's maker, the daily token limit, what is
sent, and the way to Agents."""

import from "@jac/runtime" { Link }
import from "sonner" { toast }

glob:pub AI_CHANGED: str = "flowline:ai-changed",
         AI_HELP: str = "Agents and the chat run on your own keys, within a daily "
             "limit.";

def:pub AiSection -> JsxElement;
