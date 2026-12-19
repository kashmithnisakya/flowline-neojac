"""The chat panel's head: the chat's name and agent, then History, New and Close."""

glob CLOSE_PATH: str = "m4 4 8 8M12 4l-8 8";

def:pub ChatHead(
    title: any,
    agent: str,
    working: bool,
    listing: bool,
    roomy: bool,
    onHistory: Callable[[], any],
    onNew: Callable[[], any],
    onClose: Callable[[], any],
) -> JsxElement;
