impl own_address -> str {
    named = os.environ.get("JAC_AUTH_ORIGIN", "").strip().rstrip("/");
    at = os.environ.get("JAC_FLOWLINE_LISTEN", "").strip() or "127.0.0.1:8000";
    return named or "http://" + at;
}

impl sandbox_host -> str {
    named = os.environ.get("FLOWLINE_SANDBOX", "").strip();
    return named if named in SANDBOX_HOSTS else "";
}

impl sandbox_name(run: str, attempt: int) -> str {
    return "flowline-run-"
        + hashlib.sha256(run.encode()).hexdigest()[:16]
        + "-"
        + str(attempt);
}

impl start_sandbox(job: dict[str, any]) -> str {
    host = sandbox_host();
    name = sandbox_name(str(job["run"]), int(job["attempt"]));
    if not host {
        return "";
    }
    if sandbox_alive(name) {
        return name;
    }
    started = False;
    try {
        if host == "fake" {
            started = fake_start(name, job);
        } elif host == "docker" {
            started = docker_start(name, job);
        } else {
            started = sandjac_start(name, job);
        }
    } except Exception as e {
        log().warning("sandbox " + name + " raised " + type(e).__name__);
    }
    if not started {
        stop_sandbox(name);
        return "";
    }
    log().info("sandbox " + name + " started on " + host);
    return name;
}

impl stop_sandbox(name: str) {
    if sandbox_host() == "docker" {
        docker_stop(name);
    } elif sandbox_host() == "sandjac" {
        sandjac("DELETE", name);
    } else {
        fake_stop(name);
    }
}

impl sandbox_alive(name: str) -> bool {
    if sandbox_host() == "docker" {
        seen = docker([
            "inspect",
            "--type=container",
            "--format={{.State.Running}}",
            name,
        ]);
        return str(seen["out"]).strip() == "true";
    }
    if sandbox_host() == "sandjac" {
        return sandjac("GET", name)["state"] in ("starting", "running");
    }
    return name in children.snapshot();
}

impl note_end(name: str, code: str) {
    if code in ["0", "-9", "137", ""] {
        log().info("sandbox " + name + " ended");
    } else {
        log().warning("sandbox " + name + ": its bridge exited with " + code);
    }
}

impl folder_of(name: str) -> str {
    return os.path.join(tempfile.gettempdir(), "flowline-sandboxes", name);
}

impl bridge_command -> list[str] {
    return shlex.split(os.environ.get("FLOWLINE_BRIDGE", ""));
}

impl fake_start(name: str, job: dict[str, any]) -> bool {
    program = bridge_command();
    if not program {
        log().warning("sandbox " + name + ": FLOWLINE_BRIDGE names no bridge to run");
        return False;
    }
    folder = folder_of(name);
    work = os.path.join(folder, "work");
    os.makedirs(os.path.dirname(folder), mode=0o700, exist_ok=True);
    os.mkdir(folder, 0o700);
    os.mkdir(work, 0o700);
    job_file = os.path.join(folder, "job.json");
    fd = os.open(job_file, os.O_WRONLY | os.O_CREAT | os.O_EXCL, 0o600);
    os.write(fd, json.dumps(job).encode());
    os.close(fd);
    with open(os.path.join(folder, "bridge.log"), "wb") as said {
        child = subprocess.Popen(
            [*program, "run", job_file, work],
            cwd=work,
            env={"PATH": os.environ.get("PATH", ""), "HOME": folder},
            stdin=subprocess.DEVNULL,
            stdout=said,
            stderr=subprocess.STDOUT,
            start_new_session=True,
        );
    }
    children[name] = child.pid;
    threading.Thread(
        target=fake_see_out, args=(name, child.pid), name="sandbox", daemon=True
    ).start();
    return True;
}

impl fake_see_out(name: str, pid: int) {
    code = "";
    try {
        code = str(os.waitstatus_to_exitcode(os.waitpid(pid, 0)[1]));
    } except ChildProcessError {}
    try {
        os.killpg(pid, signal.SIGKILL);
    } except OSError {}
    shutil.rmtree(folder_of(name), ignore_errors=True);
    try {
        children.pop(name);
    } except KeyError {}
    note_end(name, code);
}

impl fake_stop(name: str) {
    pid = children.snapshot().get(name, 0);
    if pid {
        try {
            os.killpg(pid, signal.SIGKILL);
        } except OSError {}
    }
    for turn in range(200) {
        if not sandbox_alive(name) {
            break;
        }
        time.sleep(0.05);
    }
    shutil.rmtree(folder_of(name), ignore_errors=True);
}

impl address_of(url: str) -> str {
    try {
        parts = urlsplit(url);
        port = parts.port or {"https": 443, "http": 80}.get(parts.scheme, 0);
        return parts.hostname + ":" + str(port) if parts.hostname and port else "";
    } except ValueError {
        return "";
    }
}

impl seen_from_docker(url: str) -> str {
    parts = urlsplit(url);
    if parts.hostname not in LOCAL_NAMES {
        return url;
    }
    port = ":" + str(parts.port) if parts.port else "";
    return parts.scheme + "://host.docker.internal" + port + parts.path;
}

impl way_out(job: dict[str, any]) -> list[str] {
    row = acp_agent(str(job["agent"]["key"]));
    model = model_base(str(row["provider"])) if row else "";
    key = str((job.get("repo") or {}).get("proxy_key") or "");
    github = address_of(GITHUB_WEB);
    reach = [address_of(str(job["flowline"])), github, address_of(model)];
    if not all(reach) {
        return [];
    }
    if key {
        reach[1] = github + "#" + hashlib.sha256(key.encode()).hexdigest();
        if (job["agent"].get("lend") or {}).get("to") {
            reach[2] = reach[2] + "#" + hashlib.sha256(key.encode()).hexdigest();
        }
    }
    return reach;
}

impl job_archive(job: dict[str, any]) -> bytes {
    body = json.dumps(job).encode();
    packed = tarfile.TarInfo("job.json");
    packed.size = len(body);
    packed.mode = 0o400;
    packed.uid = BRIDGE_USER;
    packed.gid = BRIDGE_USER;
    held = io.BytesIO();
    with tarfile.open(fileobj=held, mode="w") as tar {
        tar.addfile(packed, io.BytesIO(body));
    }
    return held.getvalue();
}

impl docker(
    args: list[str], sent: bytes = b"", seconds: int | None = DOCKER_SECONDS
) -> dict[str, any] {
    try {
        done = subprocess.run(
            ["docker", *args], input=sent, capture_output=True, timeout=seconds
        );
        return {
            "ok": done.returncode == 0,
            "out": done.stdout.decode("utf-8", "replace"),
            "why": done.stderr.decode("utf-8", "replace").strip()[:300],
        };
    } except subprocess.TimeoutExpired {
        return {"ok": False, "out": "", "why": "no answer in time"};
    } except OSError {
        return {"ok": False, "out": "", "why": "the docker command cannot be run"};
    }
}

impl docker_ready -> bool {
    seen = docker(["version", "--format={{.Server.Version}}"]);
    first = str(seen["out"]).strip().split(".")[0];
    if not seen["ok"] or not first.isdigit() {
        log().warning("sandbox: Docker is not answering: " + str(seen["why"]));
        return False;
    }
    if int(first) < DOCKER_OLDEST {
        log().warning(
            "sandbox: Docker "
                + first
                + " cannot close a sandbox's network, it takes 28",
        );
        return False;
    }
    return True;
}

impl docker_steps(name: str, reach: list[str]) -> list[list[str]] {
    image = os.environ.get("FLOWLINE_SANDBOX_IMAGE", "").strip() or "flowline-bridge";
    door = name + "-egress";
    out = name + "-out";
    label = "--label=flowline.sandbox=" + name;
    memory = str(RUN_LIMITS["memory_mb"]) + "m";
    proxy = "http://egress:3128";
    return [
        [
            "network",
            "create",
            "--internal",
            "--opt=com.docker.network.bridge.gateway_mode_ipv4=isolated",
            label,
            name,
        ],
        ["network", "create", label, out],
        [
            "create",
            "--name=" + door,
            label,
            *HARDENED,
            "--network=" + out,
            "--add-host=host.docker.internal:host-gateway",
            "--user=65534:65534",
            "--read-only",
            "--memory=128m",
            "--pids-limit=64",
            "--entrypoint=/opt/flowline/bridge",
            image,
            "egress",
            *reach,
        ],
        ["network", "connect", "--alias=egress", name, door],
        ["start", door],
        [
            "create",
            "--name=" + name,
            label,
            *HARDENED,
            "--cap-add=SETUID",
            "--cap-add=SETGID",
            "--cap-add=SETPCAP",
            "--cap-add=KILL",
            "--init",
            "--network=" + name,
            "--memory=" + memory,
            "--memory-swap=" + memory,
            "--cpus=" + str(RUN_LIMITS["cpus"]),
            "--pids-limit=" + str(RUN_LIMITS["pids"]),
            "--env=HTTP_PROXY=" + proxy,
            "--env=HTTPS_PROXY=" + proxy,
            "--env=http_proxy=" + proxy,
            "--env=https_proxy=" + proxy,
            image,
        ],
        ["cp", "--archive", "-", name + ":/run/flowline"],
        ["start", name],
    ];
}

impl told_job(job: dict[str, any]) -> dict[str, any] {
    return {
        **job,
        "flowline": seen_from_docker(str(job["flowline"])),
        "repo": {
            **(job.get("repo") or {}),
            "proxy_key": secrets.token_urlsafe(PROXY_KEY_BYTES),
        },
    };
}

impl sandjac(method: str, name: str, body: str = "") -> dict[str, any] {
    at = urlsplit(os.environ.get("FLOWLINE_SANDJAC_URL", "").strip());
    got: dict[str, any] = {"state": "", "why": "no answer"};
    if at.scheme not in ("http", "https") or not at.hostname {
        return {"state": "", "why": "FLOWLINE_SANDJAC_URL is not an address"};
    }
    c = http.client.HTTPSConnection(at.hostname, at.port, timeout=SANDJAC_SECONDS)
        if at.scheme == "https"
        else http.client.HTTPConnection(at.hostname, at.port, timeout=SANDJAC_SECONDS);
    try {
        c.request(
            method,
            at.path.rstrip("/") + "/v1/sandboxes/" + name,
            body=body.encode() if body else None,
            headers={"x-jac-key": os.environ.get("FLOWLINE_SANDJAC_KEY", "").strip()},
        );
        r = c.getresponse();
        said = json.loads(r.read() or b"{}");
        box = said.get("sandbox") or {};
        why = (said.get("problem") or {}).get("message") or box.get("reason");
        got = {
            "state": str(box.get("state") or ""),
            "why": str(why or "status " + str(r.status))[:300],
        };
    } except (OSError, ValueError, http.client.HTTPException) as e {
        got["why"] = type(e).__name__;
    } finally {
        c.close();
    }
    return got;
}

impl sandjac_spec(told: dict[str, any], reach: list[str]) -> dict[str, any] {
    rows: list[dict[str, any]] = [];
    for (i, asked) in enumerate(reach) {
        (address, _, digest) = asked.partition("#");
        rows.append({"address": address, "private": i == 0, "key_sha256": digest});
    }
    return {
        "image": os.environ.get("FLOWLINE_SANDBOX_IMAGE", "").strip()
            or "flowline-bridge",
        "isolation": os.environ.get("FLOWLINE_SANDJAC_ISOLATION", "").strip()
            or "gvisor",
        "limits": {
            "memory_mb": RUN_LIMITS["memory_mb"],
            "cpus": RUN_LIMITS["cpus"],
            "processes": RUN_LIMITS["pids"],
        },
        "expires_in_seconds": SANDJAC_LONGEST_SECONDS,
        "capabilities": ["SETUID", "SETGID", "SETPCAP", "KILL"],
        "files": [
            {
                "path": "/run/flowline/job.json",
                "content_base64": base64.b64encode(json.dumps(told).encode()).decode(),
                "mode": "0400",
                "uid": BRIDGE_USER,
                "gid": BRIDGE_USER,
            },
        ],
        "egress": rows,
    };
}

impl sandjac_start(name: str, job: dict[str, any]) -> bool {
    told = told_job(job);
    reach = way_out(told);
    if not reach {
        log().warning(
            "sandbox " + name + ": an address it needs is missing from the job"
        );
        return False;
    }
    got = sandjac("PUT", name, json.dumps(sandjac_spec(told, reach)));
    until = time.monotonic() + SANDJAC_START_SECONDS;
    while got["state"] == "starting" and time.monotonic() < until {
        time.sleep(0.5);
        got = sandjac("GET", name);
    }
    if got["state"] != "running" {
        log().warning("sandbox " + name + ": Sandjac: " + str(got["why"]));
    }
    return got["state"] == "running";
}

impl docker_start(name: str, job: dict[str, any]) -> bool {
    told = told_job(job);
    reach = way_out(told);
    if not reach {
        log().warning(
            "sandbox " + name + ": an address it needs is missing from the job"
        );
        return False;
    }
    if not docker_ready() {
        return False;
    }
    for step in docker_steps(name, reach) {
        done = docker(step, job_archive(told) if step[0] == "cp" else b"");
        if not done["ok"] {
            log().warning(
                "sandbox " + name + ": docker " + step[0] + ": " + str(done["why"])
            );
            return False;
        }
    }
    threading.Thread(
        target=docker_see_out, args=(name,), name="sandbox", daemon=True
    ).start();
    return True;
}

impl docker_see_out(name: str) {
    ended = docker(["wait", name], b"", None);
    note_end(name, str(ended["out"]).strip());
    docker_stop(name);
}

impl docker_stop(name: str) {
    with tidying {
        for step in [
            ["rm", "--force", "--volumes", name, name + "-egress"],
            ["network", "rm", name, name + "-out"],
        ] {
            done = docker(step);
            why = str(done["why"]);
            if not done["ok"] and "No such" not in why and "not found" not in why {
                log().warning("sandbox " + name + ": docker " + step[0] + ": " + why);
            }
        }
    }
}

impl log -> logging.Logger {
    return logging.getLogger("flowline.sandbox");
}
