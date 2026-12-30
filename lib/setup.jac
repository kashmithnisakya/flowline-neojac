"""Setup's steps in the address, the GitHub install it finishes once, and the import it
runs after a repository is linked."""

import from "sonner" { toast }
import from "@jac/runtime" { navigate }

glob:pub SETUP_ORDER: list[str] = ["workspace", "github", "agents", "tests"],
         SETUP_ROUNDS: int = 6,
         INSTALL_BACK: str = "flowline-install-back";
glob INSTALL_DONE: dict[str, any] = {"pending": None};

def:pub askedStep -> str;
def:pub showStep(step: str);
def:pub backToSetup(path: str, search: str) -> bool;
async def finishInstall(code: str, installId: int, state: str);
async def:pub installFromAddress;
async def:pub pullIssues -> int;
async def:pub listRepos -> dict[str, any];
async def:pub linkRepo(full: str, projectId: str, bring: bool) -> str;
async def:pub saveTests(agent: AgentView, text: str, place: str) -> str;
