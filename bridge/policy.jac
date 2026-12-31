"""What the bridge answers when the coding agent asks to do something."""

import os;

glob REJECTS: list[str] = ["reject_once", "reject_always"],
     READS: list[str] = ["read", "search"],
     FILE_KINDS: list[str] = ["edit", "delete", "move"],
     RULES: dict[str, dict[str, str]] = {
         "edit": {"suggest": "ask", "apply": "allow"},
         "delete": {"suggest": "ask", "apply": "allow"},
         "move": {"suggest": "ask", "apply": "allow"},
         "execute": {"suggest": "ask", "apply": "ask"},
         "fetch": {"suggest": "ask", "apply": "ask"},
     },
     PATH_KEYS: list[str] = [
         "file_path",
         "path",
         "notebook_path",
         "source",
         "destination",
     ],
     CHAINS: list[str] = [";", "&", "|", "$", "`", "<", ">", "(", ")", "\n", "\r"],
     ONLY_READS: str = "this run may only read.",
     OUTSIDE: str = "it is outside the checkout.",
     IN_GIT: str = "nothing under .git is the agent's.",
     NO_FILE: str = "it names no file.",
     NEEDS_PERSON: str = "only a person may allow it.",
     NOBODY: str = "nobody watches this run: its project runs on its own.",
     NO_ONCE: str = "the agent offered no way to allow it once.",
     SAID_NO: str = "a person said no.",
     NO_ANSWER: str = "nobody answered in time.",
     ONCE: list[str] = ["allow_once", "reject_once"];

obj Verdict {
    has say: str,
        why: str = "";
}

def decide(asked: dict[str, any], policy: dict[str, any], work: str) -> Verdict;
def unwatched(said: Verdict, policy: dict[str, any]) -> Verdict;
def paths_of(step: dict[str, any]) -> list[str];
def outside(path: str, work: str) -> str;
def command_of(step: dict[str, any]) -> str;
def listed(command: str, commands: any) -> bool;
def allowance(options: any) -> dict[str, any];
def once_options(options: any) -> list[dict[str, str]];
def refusal(options: any) -> dict[str, any];
