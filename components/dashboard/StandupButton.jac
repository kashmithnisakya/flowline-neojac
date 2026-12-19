"""The Overview's dashed AI button, which opens the chat with a standup prompt filled in."""

glob STANDUP_PROMPT: str = "Write today's standup from this workspace: what finished since "
    "yesterday, what is moving, what is blocked and why, and anything overdue. One short line "
    "each, ready to paste into a team channel.";

def:pub StandupButton(className: str = "") -> JsxElement;
