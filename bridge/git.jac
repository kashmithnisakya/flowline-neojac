"""The repository a run works on: the checkout the agent may only read, and the bridge's
own git folder."""

import asyncio;
import os;
import shutil;
import from asyncio.subprocess { DEVNULL, PIPE }
import from urllib.parse { urlsplit }

glob CLONE_SECONDS: float = 900.0,
     PROXY_USER: str = "flowline",
     SHUT: int = 0o027,
     OPEN: int = 0o007,
     GIT_SECONDS: float = 120.0,
     CLONE_DEPTH: int = 50,
     SIZED_FILES: int = 50,
     GREP_PATHS: int = 2000,
     PUSH_SAYS: list[str] = [
         "[remote rejected]",
         "! [rejected]",
         "remote: error:",
         "remote: Permission",
     ],
     NO_ENTRY: list[str] = [
         "could not read Username",
         "Authentication failed",
         "Repository not found",
     ],
     PASSED_ON: list[str] = [
         "PATH",
         "HOME",
         "HTTP_PROXY",
         "HTTPS_PROXY",
         "http_proxy",
         "https_proxy",
         "NO_PROXY",
         "no_proxy",
     ];

class GitFailed(Exception) {}

obj Part {
    has path: str = "",
        old: str = "",
        rows: list[str] = [],
        body: bool = False;
}

obj Checkout {
    has work: str,
        kept: str,
        proxy_key: str = "",
        base: str = "",
        head: str = "";

    def plain -> list[str];
    async def changes -> int;
    async def staged -> str;
    async def holds(secrets: list[str]) -> bool;
    async def sizes(paths: list[str]) -> dict[str, int];
    async def commit(author: dict[str, any], message: str) -> str;
    async def push(url: str, token: str, branch: str);
}

def surroundings -> dict[str, str];
def login(url: str) -> list[str];
def proxied(key: str) -> dict[str, str];
def reach_env(token: str, key: str) -> dict[str, str];
async def git(
    args: list[str],
    more: dict[str, str] = {},
    seconds: float = GIT_SECONDS,
    mask: int = SHUT,
    ok: list[int] = [0],
) -> str;
def shut(folder: str);
def reason(err: str, code: int) -> str;
def binary_paths(diff: str) -> list[str];
def size_words(size: int) -> str;
def shown_diff(diff: str, most: int, sizes: dict[str, int] = {}) -> str;
async def pull_head(repo: dict[str, any], work: str, token: str, mask: int);
async def clone(
    repo: dict[str, any], work: str, kept: str, writable: bool = False
) -> Checkout;
