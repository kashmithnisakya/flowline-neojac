impl surroundings -> dict[str, str] {
    return {k: os.environ[k] for k in PASSED_ON if os.environ.get(k)};
}

impl login(url: str) -> list[str] {
    parts = urlsplit(url);
    place = "credential." + parts.scheme + "://" + parts.netloc + ".helper=";
    helper = "!f() { echo username=x-access-token; echo "
        "\"password=$FLOWLINE_CLONE_TOKEN\"; }; f";
    return ["-c", "credential.helper=", "-c", place + helper];
}

impl proxied(key: str) -> dict[str, str] {
    parts = urlsplit(
        os.environ.get("HTTPS_PROXY") or os.environ.get("https_proxy") or ""
    );
    if not key or not parts.hostname {
        return {};
    }
    url = parts.scheme
        + "://"
        + PROXY_USER
        + ":"
        + key
        + "@"
        + parts.netloc.rpartition("@")[2];
    return {
        "HTTP_PROXY": url,
        "HTTPS_PROXY": url,
        "http_proxy": url,
        "https_proxy": url,
        "GIT_HTTP_PROXY_AUTHMETHOD": "basic",
    };
}

impl reach_env(token: str, key: str) -> dict[str, str] {
    return {**({"FLOWLINE_CLONE_TOKEN": token} if token else {}), **proxied(key)};
}

impl git(
    args: list[str],
    more: dict[str, str] = {},
    seconds: float = GIT_SECONDS,
    mask: int = SHUT,
    ok: list[int] = [0],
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
    if child.returncode not in ok {
        raise GitFailed(reason(err.decode("utf-8", "replace"), int(child.returncode)));
    }
    return out.decode("utf-8", "replace");
}

impl reason(err: str, code: int) -> str {
    lines = [row.strip() for row in err.strip().splitlines() if row.strip()];
    told = [row for row in lines if any([sign in row for sign in PUSH_SAYS])];
    why = "git ended with " + str(code);
    if told {
        why = told[0];
    } elif lines {
        why = lines[-1];
    }
    if any([sign in why for sign in NO_ENTRY]) {
        why = "it is private, or there is no such repository";
    }
    return why[:300];
}

impl clone(
    repo: dict[str, any], work: str, kept: str, writable: bool = False
) -> Checkout {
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
    key = str(repo.get("proxy_key") or "");
    await git(asked, reach_env(token, key), CLONE_SECONDS, mask);
    made = Checkout(work=work, kept=kept, proxy_key=key);
    made.base = (await git(["-C", work, "symbolic-ref", "--short", "HEAD"])).strip();
    try {
        made.head = (await git(["-C", work, "rev-parse", "--verify", "HEAD"])).strip();
    } except GitFailed {
        raise GitFailed("the repository has no commits yet");
    }
    start = "HEAD";
    if int(repo.get("pr_number") or 0) > 0 {
        await pull_head(repo, work, token, mask);
        start = "FETCH_HEAD";
    }
    await git(
        ["-C", work, "checkout", "--quiet", "-b", str(repo["branch"]), start],
        {},
        GIT_SECONDS,
        mask,
    );
    made.head = (await git(["-C", work, "rev-parse", "--verify", "HEAD"])).strip();
    await asyncio.to_thread(shutil.copytree, os.path.join(work, ".git"), kept);
    if writable {
        os.chmod(work, os.stat(work).st_mode | 0o070);
        await asyncio.to_thread(shut, os.path.join(work, ".git"));
    } else {
        os.chmod(work, os.stat(work).st_mode & 0o7755);
    }
    return made;
}

impl pull_head(repo: dict[str, any], work: str, token: str, mask: int) {
    url = str(repo["clone_url"]);
    number = str(int(repo["pr_number"]));
    asked = [
        *(login(url) if token else []),
        "-C",
        work,
        "fetch",
        "--quiet",
        "--no-tags",
        "--depth=" + str(CLONE_DEPTH),
        "--",
        url,
        "refs/pull/" + number + "/head",
    ];
    try {
        await git(
            asked,
            reach_env(token, str(repo.get("proxy_key") or "")),
            CLONE_SECONDS,
            mask,
        );
    } except GitFailed as e {
        raise GitFailed("pull request #" + number + " could not be fetched: " + str(e));
    }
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

impl Checkout.plain -> list[str] {
    return [
        "--git-dir=" + self.kept,
        "--work-tree=" + self.work,
        "-c",
        "core.hooksPath=/dev/null",
        "-c",
        "core.quotepath=off",
    ];
}

impl Checkout.changes -> int {
    listed = await git([
        *self.plain(),
        "status",
        "--porcelain",
        "-z",
        "--untracked-files=all",
        "--ignore-submodules=all",
        "--no-renames",
    ]);
    return len([row for row in listed.split("\0") if row]);
}

impl Checkout.staged -> str {
    await git([*self.plain(), "add", "--all"]);
    return await git([
        *self.plain(),
        "diff",
        "--cached",
        "--no-color",
        "--no-ext-diff",
        "--no-textconv",
        "--no-renames",
        "--submodule=short",
    ]);
}

impl Checkout.holds(secrets: list[str]) -> bool {
    told = [s for s in secrets if s and "\n" not in s];
    names = await git([
        *self.plain(),
        "diff",
        "--cached",
        "--name-only",
        "-z",
        "--no-renames",
        "--diff-filter=d",
    ]);
    paths = [n for n in names.split("\0") if n];
    if not told or not paths {
        return False;
    }
    only = ["--", *paths] if len(paths) <= GREP_PATHS else [];
    listed = os.path.join(self.kept, "flowline-secrets");
    fd = os.open(listed, os.O_WRONLY | os.O_CREAT | os.O_TRUNC, 0o600);
    try {
        os.write(fd, ("\n".join(told) + "\n").encode());
    } finally {
        os.close(fd);
    }
    found = "";
    try {
        found = await git(
            [
                "--literal-pathspecs",
                *self.plain(),
                "grep",
                "--cached",
                "-a",
                "-F",
                "-l",
                "-z",
                "-f",
                listed,
                *only,
            ],
            ok=[0, 1],
        );
    } finally {
        os.remove(listed);
    }
    return found != "";
}

impl Checkout.sizes(paths: list[str]) -> dict[str, int] {
    found: dict[str, int] = {};
    for path in paths[:SIZED_FILES] {
        try {
            found[path] = int(
                (await git([*self.plain(), "cat-file", "-s", ":" + path])).strip()
            );
        } except GitFailed {
            continue;
        } except ValueError {
            continue;
        }
    }
    return found;
}

impl Checkout.commit(author: dict[str, any], message: str) -> str {
    await git([
        *self.plain(),
        "-c",
        "user.name=" + str(author.get("name") or "Flowline"),
        "-c",
        "user.email=" + str(author.get("email") or "flowline@users.noreply.github.com"),
        "-c",
        "commit.gpgsign=false",
        "commit",
        "--quiet",
        "--no-verify",
        "-m",
        message or "A Flowline coding run",
    ]);
    return (await git([*self.plain(), "rev-parse", "--verify", "HEAD"])).strip();
}

impl Checkout.push(url: str, token: str, branch: str) {
    await git(
        [
            *(login(url) if token else []),
            *self.plain(),
            "push",
            "--quiet",
            "--no-verify",
            "--",
            url,
            "HEAD:refs/heads/" + branch,
        ],
        reach_env(token, self.proxy_key),
        CLONE_SECONDS,
    );
}

impl binary_paths(diff: str) -> list[str] {
    found: list[str] = [];
    path = "";
    for row in diff.split("\n") {
        if row.startswith("diff --git ") {
            path = row.split(" b/", 1)[-1];
        } elif row.startswith("Binary files") and path {
            found.append(path);
        }
    }
    return found;
}

impl size_words(size: int) -> str {
    if size < 1024 {
        return str(size) + (" byte" if size == 1 else " bytes");
    }
    if size < 1048576 {
        return str(round(size / 1024)) + " KB";
    }
    return str(round(size / 1048576, 1)) + " MB";
}

impl shown_diff(diff: str, most: int, sizes: dict[str, int] = {}) -> str {
    parts: list[Part] = [];
    for row in diff.rstrip("\n").split("\n") {
        if row.startswith("diff --git ") {
            parts.append(Part(path=row.split(" b/", 1)[-1]));
            continue;
        }
        if not parts {
            continue;
        }
        p = parts[-1];
        if p.body {
            p.rows.append(row);
        } elif row.startswith("--- a/") {
            p.old = row[6:];
        } elif row.startswith("+++ b/") {
            p.path = row[6:];
        } elif row.startswith("+++ /dev/null") and p.old {
            p.path = p.old;
        } elif row.startswith("@@") {
            p.body = True;
            p.rows.append(row);
        } elif row.startswith("Binary files") {
            size = ", " + size_words(sizes[p.path]) if p.path in sizes else "";
            p.rows.append("(a binary file" + size + ")");
        }
    }
    heads = ["--- " + p.path + "\n+++ " + p.path for p in parts];
    room = most - 120;
    out: list[str] = [];
    used = 0;
    cut = 0;
    for (i, p) in enumerate(parts) {
        after = sum([len(h) + 1 for h in heads[i + 1:]]);
        if used + len(heads[i]) + 1 > room {
            out.append("… and " + str(len(parts) - i) + " more files");
            cut += sum([len(q.rows) for q in parts[i:]]);
            break;
        }
        out.append(heads[i]);
        used += len(heads[i]) + 1;
        for row in p.rows {
            if cut or used + len(row) + 1 + after > room {
                cut += 1;
                continue;
            }
            out.append(row);
            used += len(row) + 1;
        }
    }
    if cut {
        out.append("… " + str(cut) + " lines of the change are not shown here.");
    }
    return "\n".join(out);
}
