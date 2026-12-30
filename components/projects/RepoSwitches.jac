"""One repository's switches on its project's Settings tab: what comes in from GitHub,
then what Flowline writes back."""

glob FROM_GITHUB: list[list[str]] = [
         [
             "auto_sync",
             "Import new issues",
             "New issues become tasks on the first step, and closed ones land on Done.",
         ],
         [
             "auto_done",
             "Move tasks to Done",
             "When the issue closes or its pull request merges.",
         ],
     ],
     TO_GITHUB: list[list[str]] = [
         [
             "auto_close",
             "Close finished issues",
             "When the task reaches Done. Moving it back reopens the issue.",
         ],
         ["label_sync", "Sync labels", "Adds the flow line's labels as work moves."],
         [
             "auto_issue",
             "Create an issue for each new task",
             "In a public repository anyone can read the title and notes.",
         ],
     ];

def:pub RepoSwitches(repo: RepoView, onChanged: Callable[[], any]) -> JsxElement;
