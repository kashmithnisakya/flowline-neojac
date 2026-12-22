impl surroundings -> dict[str, str] {
    return {k: os.environ[k] for k in PASSED_ON if os.environ.get(k)};
}

impl login(url: str) -> list[str] {
    parts = urlsplit(url);
    place = "credential." + parts.scheme + "://" + parts.netloc + ".helper=";
    helper = "!f() { echo username=x-access-token; echo \"password=$FLOWLINE_CLONE_TOKEN\"; }; f";
    return ["-c", "credential.helper=", "-c", place + helper];
}

impl git(
    args: list[str], more: dict[str, str] = {}, seconds: float = GIT_SECONDS, mask: int = SHUT
) -> str {
    child = await asyncio.create_subprocess_exec(
        "git",
        *args,
        stdin=DEVNULL,
        stdout=PIPE,
        stderr=PIPE,
        umask=mask,
        env={
            **surroundings(),
            "LC_ALL": "C",
            "GIT_TERMINAL_PROMPT": "0",
            "GIT_ALLOW_PROTOCOL": "https:http:file",
            **more,
        },
    );
    try {
        (out, err) = await asyncio.wait_for(child.communicate(), seconds);
    } except TimeoutError {
        raise GitFailed("git took too long");
    } finally {
        if child.returncode is None {
            child.kill();
        }
    }
    if child.returncode != 0 {
        lines = err.decode("utf-8", "replace").strip().splitlines();
        why = lines[-1][:300] if lines else "git ended with " + str(child.returncode);
        if any([sign in why for sign in NO_ENTRY]) {
            why = "it is private, or there is no such repository";
        }
        raise GitFailed(why);
    }
    return out.decode("utf-8", "replace");
}

impl clone(repo: dict[str, any], work: str, kept: str, writable: bool = False) -> Checkout {
    url = str(repo["clone_url"]);
    token = str(repo.get("clone_token") or "");
    base = str(repo.get("base") or "");
    asked = [
        *(login(url) if token else []),
        "clone",
        "--quiet",
        "--single-branch",
        "--no-tags",
        "--depth=" + str(CLONE_DEPTH),
        *(["--branch=" + base] if base else []),
        "--",
        url,
        work,
    ];
    mask = OPEN if writable else SHUT;
    await git(asked, {"FLOWLINE_CLONE_TOKEN": token} if token else {}, CLONE_SECONDS, mask);
    made = Checkout(work=work, kept=kept);
    made.base = (await git(["-C", work, "symbolic-ref", "--short", "HEAD"])).strip();
    try {
        made.head = (await git(["-C", work, "rev-parse", "--verify", "HEAD"])).strip();
    } except GitFailed {
        raise GitFailed("the repository has no commits yet");
    }
    await git(["-C", work, "checkout", "--quiet", "-b", str(repo["branch"])]);
    await asyncio.to_thread(shutil.copytree, os.path.join(work, ".git"), kept);
    if writable {
        os.chmod(work, os.stat(work).st_mode | 0o070);
        await asyncio.to_thread(shut, os.path.join(work, ".git"));
    } else {
        os.chmod(work, os.stat(work).st_mode & 0o7755);
    }
    return made;
}

impl shut(folder: str) {
    for (place, folders, files) in os.walk(folder) {
        for name in [".", *files] {
            path = os.path.join(place, name);
            if not os.path.islink(path) {
                os.chmod(path, os.stat(path).st_mode & 0o7755);
            }
        }
    }
}

impl Checkout.changes -> int {
    listed = await git([
        "--git-dir=" + self.kept,
        "--work-tree=" + self.work,
        "status",
        "--porcelain",
        "-z",
        "--untracked-files=all",
        "--ignore-submodules=all",
        "--no-renames",
    ]);
    return len([row for row in listed.split("\0") if row]);
}
