"""A repository's writes from a project's Settings tab: its five switches, which one is
main, and taking it off."""

import from "sonner" { toast }

glob SWITCH_WORDS: dict[str, list[str]] = {
    "auto_sync": [
        "Importing issues on. Its open issues arrive on the next sync.",
        "Importing issues turned off",
    ],
    "auto_done": [
        "Closed issues and merged pull requests will move their tasks to Done",
        "Moving tasks to Done turned off",
    ],
    "auto_close": [
        "A task reaching Done closes its issue, and moving it back reopens it",
        "Closing issues from Flowline turned off",
    ],
    "label_sync": [
        "Moves will add the flow line's labels on GitHub",
        "Writing labels to GitHub turned off",
    ],
    "auto_issue": [
        "Each new task in this project will open a GitHub issue here",
        "New tasks will not open GitHub issues",
    ],
};

async def:pub flipRepo(key: str, repoId: str, on: bool) -> bool;
async def:pub makeMainRepo(projectId: str, repoId: str) -> bool;
async def:pub removeRepo(repoId: str) -> bool;
async def:pub pickableRepos -> list[GhRepoRow];
