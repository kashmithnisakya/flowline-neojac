"""Choose a coding agent, for every role or for one: a dialog, and a sheet from the bottom on a phone."""

glob CHOOSE_TITLE: str = "Choose a coding agent",
     CHOOSE_HELP: str = ("Each works with your roles and skill files, and on Building changes "
         "files and runs commands. It uses your own key: its maker bills you, and sees the task, "
         "the code and the changes.");

def smallWindow -> bool;

def:pub ChooseAgent(
    open: bool, opener: str, onOpenChange: Callable[[bool], any], children: any = None
) -> JsxElement;
