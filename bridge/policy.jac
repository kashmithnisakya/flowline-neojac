"""What the bridge answers when the coding agent asks to do something."""

glob REJECTS: list[str] = ["reject_once", "reject_always"];

def refusal(options: any) -> dict[str, any];
