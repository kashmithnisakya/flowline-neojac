#!/usr/bin/env python3
"""A local stand-in for the handful of GitHub endpoints the app calls, so the
smoke suite can connect an installation, back-fill a repo and receive
webhooks with no credentials. Point the app at it with GITHUB_API_BASE and
GITHUB_WEB_BASE; the gate sets its state through POST /_stub/reset. POST
/_stub/git makes a bare repository with the files it is sent, which git can
clone from <stub>/<owner>/<name>.git; one sent with "private" asks git for a
token minted for it. A push takes a token minted for that repository with
Contents: write, and a pull request opened on a pushed branch gets its
refs/pull/<n>/head. Each installation has accepted Contents: write unless the
reset or POST /_stub/contents says otherwise, and a token asked for one
repository and a permission is refused as GitHub refuses it. POST
/_stub/pull_rules says what the checks of a pull request opened later with a
title will answer, and how its merge goes.
Usage: github_stub.py [port] [host]. The host is 127.0.0.1 unless given: in a
cluster the stub listens on 0.0.0.0, so the app's pods reach it."""
import atexit
import base64
import itertools
import json
import os
import re
import shutil
import signal
import subprocess
import sys
import tempfile
import threading
import time
from contextlib import suppress
from datetime import datetime, timedelta, timezone
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer
from urllib.parse import parse_qs, unquote, urlparse

STATE = {"installations": [], "repos": {}, "next_number": 1000, "calls": [], "labels": {},
         "pulls": {}, "faults": [], "reviews": [], "contents": {}, "private": [], "minted": [],
         "repo_tokens": {}, "git_auth": [], "pushes": [], "said": [], "model_keys": [], "comments": [],
         "merges": [], "pull_rules": []}
MINTS = itertools.count(1)
NOT_GRANTED = "The permissions requested are not granted to this installation."
NOT_IN_IT = "There is at least one repository that does not exist or is not accessible to the parent installation."
LOCK = threading.Lock()
GIT_ROOT = tempfile.mkdtemp(prefix="flowline-stub-git-")
atexit.register(shutil.rmtree, GIT_ROOT, True)
# Whoever runs the gates may have hooks, signing or a template of their own.
GIT_ENV = {"PATH": os.environ.get("PATH", ""), "GIT_CONFIG_GLOBAL": os.devnull, "GIT_CONFIG_NOSYSTEM": "1",
           "GIT_AUTHOR_NAME": "Stub", "GIT_AUTHOR_EMAIL": "stub@example.com",
           "GIT_COMMITTER_NAME": "Stub", "GIT_COMMITTER_EMAIL": "stub@example.com"}


def make_repo(full_name, files):
    """A bare repository with one commit on main, and that commit."""
    if not re.fullmatch(r"[\w-]+/[\w-]+", full_name):
        raise ValueError("not a repository's name")
    bare = os.path.join(GIT_ROOT, full_name + ".git")
    shutil.rmtree(bare, ignore_errors=True)
    with tempfile.TemporaryDirectory() as work:
        def git(*args):
            return subprocess.run(["git", *args], cwd=work, env=GIT_ENV, check=True, capture_output=True, text=True).stdout
        git("init", "-q", "-b", "main")
        for name, text in files.items():
            with open(os.path.join(work, os.path.basename(name)), "w") as f:
                f.write(text)
        git("add", ".")
        git("commit", "-qm", "First commit")
        git("clone", "-q", "--bare", ".", bare)
        return git("rev-parse", "HEAD").strip()


def bare_git(full_name, *args):
    """git in the stub's bare copy of a repository, and what it printed, or None when it failed."""
    bare = os.path.join(GIT_ROOT, full_name + ".git")
    if not os.path.isdir(bare):
        return None
    done = subprocess.run(["git", *args], cwd=bare, env=GIT_ENV, capture_output=True, text=True)
    return done.stdout.strip() if done.returncode == 0 else None


def open_pull(repo, body):
    """A pull request on a pushed branch, as GitHub opens one: 422 for a head that has one already."""
    head, base = str(body.get("head") or ""), str(body.get("base") or "")
    if bare_git(repo, "rev-parse", "--git-dir") is None:
        return 404, {"message": "Not Found"}
    if any(p["pull"].get("head", {}).get("ref") == head and p["pull"]["state"] == "open" and k.startswith(repo + "#")
           for k, p in STATE["pulls"].items()):
        return 422, {"message": "Validation Failed",
                     "errors": [{"resource": "PullRequest", "code": "custom",
                                 "message": f"A pull request already exists for {repo.split('/')[0]}:{head}."}]}
    sha = bare_git(repo, "rev-parse", "--verify", "-q", "refs/heads/" + head)
    if not sha or bare_git(repo, "rev-parse", "--verify", "-q", "refs/heads/" + base) is None:
        return 422, {"message": "Validation Failed", "errors": [{"resource": "PullRequest", "field": "head", "code": "invalid"}]}
    number = STATE["next_number"]
    STATE["next_number"] += 1
    bare_git(repo, "update-ref", f"refs/pull/{number}/head", sha)
    title = str(body.get("title") or "")
    rules = next((dict(r) for r in STATE["pull_rules"] if r["repo"] == repo and r["title"] == title), {})
    pull = {"number": number, "state": "open", "title": title, "body": str(body.get("body") or ""),
            "draft": bool(body.get("draft")), "head": {"ref": head, "sha": sha}, "base": {"ref": base},
            "html_url": f"https://github.com/{repo}/pull/{number}", "made": True,
            "merged": False, "merged_at": None, "mergeable_state": rules.get("mergeable_state", "clean")}
    STATE["pulls"][f"{repo}#{number}"] = {"pull": pull, "files": [], "rules": rules}
    return 201, pull


def head_checks(repo, sha, kind):
    """A commit's check runs or statuses, from the rules of the pull request it heads: (status, body)."""
    pr = next((p for k, p in STATE["pulls"].items() if k.startswith(repo + "#")
               and p["pull"].get("head", {}).get("sha") == sha), None)
    rules = (pr or {}).get("rules") or {}
    if rules.get("unreadable"):
        return 403, {"message": "Resource not accessible by integration"}
    if kind == "status":
        rows = [{"context": c["context"], "state": c.get("state", "success")} for c in rules.get("statuses") or []]
        return 200, {"state": "success", "statuses": rows}
    waiting = int(rules.get("pending_reads") or 0) > 0
    if waiting:
        rules["pending_reads"] -= 1
    rows = [{"name": c["name"], "status": "in_progress" if waiting else "completed",
             "conclusion": None if waiting else c.get("conclusion", "success")} for c in rules.get("checks") or []]
    return 200, {"total_count": len(rows), "check_runs": rows}


def merge_pull(repo, number, body, token):
    """PUT /pulls/{n}/merge: a merge commit of the head on its base, or the refusal the rules name."""
    pr = STATE["pulls"].get(f"{repo}#{number}")
    if not pr:
        return 404, {"message": "Not Found"}
    pull, rules = pr["pull"], pr.get("rules") or {}
    if rules.get("refuse"):
        return int(rules["refuse"].get("status", 405)), {"message": rules["refuse"]["message"]}
    if pull["state"] != "open":
        return 405, {"message": "Pull Request is not mergeable"}
    head = pull.get("head", {}).get("sha", "")
    if body.get("sha") and body["sha"] != head:
        return 409, {"message": "Head branch was modified. Review and try the merge again."}
    method = str(body.get("merge_method") or "merge")
    base = "refs/heads/" + str(pull.get("base", {}).get("ref") or "main")
    tree = bare_git(repo, "rev-parse", head + "^{tree}")
    onto = bare_git(repo, "rev-parse", "--verify", "-q", base)
    made = tree and onto and bare_git(repo, "commit-tree", tree, "-p", onto, "-p", head,
                                      "-m", f"Merge pull request #{number}")
    if made:
        bare_git(repo, "update-ref", base, made)
    stamp = datetime.now(timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ")
    pull.update({"state": "closed", "merged": True, "merged_at": stamp, "mergeable_state": "unknown",
                 "merge_commit_sha": made or "stub-merge"})
    STATE["merges"].append({"repo": repo, "number": number, "method": method, "sha": body.get("sha"),
                            "token": token})
    # As GitHub does, a merge into the default branch closes the issues the body names.
    if base == "refs/heads/main":
        for named in re.findall(r"(?i)\b(?:close[sd]?|fix(?:e[sd])?|resolve[sd]?) #(\d+)", pull.get("body", "")):
            close_item(STATE["repos"].get(repo, {}).get(int(named)), stamp)
    return 200, {"sha": made or "stub-merge", "merged": True, "message": "Pull Request successfully merged"}


def close_item(item, stamp):
    """An issue closed on GitHub's side, by a merge or a person; one already closed keeps its time."""
    if item and item["state"] != "closed":
        item.update({"state": "closed", "closed_at": stamp, "updated_at": stamp})


def follow_heads(repo):
    """After a push, an open pull request's head follows its branch, as on GitHub."""
    with LOCK:
        for key, p in STATE["pulls"].items():
            ref = p["pull"].get("head", {}).get("ref")
            if key.startswith(repo + "#") and ref and p["pull"]["state"] == "open":
                sha = bare_git(repo, "rev-parse", "--verify", "-q", "refs/heads/" + ref)
                if sha:
                    bare_git(repo, "update-ref", f"refs/pull/{p['pull']['number']}/head", sha)
                    p["pull"]["head"]["sha"] = sha


def contents_of(inst):
    """What an installation has accepted for Contents: write unless the gate said otherwise."""
    return STATE["contents"].get(str(inst), "write")


def permissions_of(inst):
    held = {"issues": "write", "pull_requests": "write", "metadata": "read"}
    if contents_of(inst) != "none":
        held["contents"] = contents_of(inst)
    return held


def known_repo(name):
    """The full name of a repository the stub holds, from its name without the owner."""
    made = [os.path.relpath(os.path.join(d, f), GIT_ROOT)[:-4] for d, dirs, _ in os.walk(GIT_ROOT)
            for f in dirs if f.endswith(".git")]
    return next((r for r in [*STATE["repos"], *made] if r.split("/", 1)[-1] == name), "")


def added_lines(patch):
    # New-file line numbers the patch adds, as GitHub accepts review comments on.
    out, line = set(), 0
    for raw in (patch or "").split("\n"):
        m = re.match(r"^@@ -\d+(?:,\d+)? \+(\d+)(?:,\d+)? @@", raw)
        if m:
            line = int(m.group(1))
            continue
        if raw.startswith("+") and not raw.startswith("+++"):
            out.add(line)
            line += 1
        elif raw.startswith("-") and not raw.startswith("---"):
            continue
        elif line:
            line += 1
    return out


def issue_item(repo, number, title, state, updated, closed=None, pull=None):
    item = {
        "number": number, "title": title, "state": state, "body": "", "labels": [],
        "assignees": [], "user": {"login": "stub-user"},
        "html_url": f"https://github.com/{repo}/{'pull' if pull else 'issues'}/{number}",
        "repository_url": f"https://api.github.com/repos/{repo}",
        "created_at": "2026-09-01T00:00:00Z", "updated_at": updated, "closed_at": closed,
        "sub_issues_summary": {"total": 0, "completed": 0},
    }
    if pull is not None:
        item["pull_request"] = {"merged_at": pull.get("merged_at")}
        item["draft"] = bool(pull.get("draft"))
    return item


class Handler(BaseHTTPRequestHandler):
    def log_message(self, *args):  # quiet
        pass

    def _send(self, status, payload):
        body = json.dumps(payload).encode()
        self.send_response(status)
        self.send_header("Content-Type", "application/json")
        self.send_header("Content-Length", str(len(body)))
        self.end_headers()
        self.wfile.write(body)

    def _token(self):
        # The bearer the app sent, so a gate can tell one installation's
        # calls from another's (install tokens are stub-install-token-<id>).
        auth = self.headers.get("Authorization") or ""
        return auth[7:] if auth.startswith("Bearer ") else ""

    def _body(self):
        length = int(self.headers.get("Content-Length") or 0)
        raw = self.rfile.read(length) if length else b""
        ctype = self.headers.get("Content-Type") or ""
        if "json" in ctype:
            try:
                return json.loads(raw or b"{}")
            except ValueError:
                return {}
        return {k: v[0] for k, v in parse_qs(raw.decode(errors="replace")).items()}

    def _git(self, url):
        """Hands a clone or a push to git's own HTTP server. A private repository, and
        any push, asks for Basic auth first, as GitHub does, and takes only a token
        minted for it; a push needs one with Contents: write that the installation
        still holds, or it is refused with 403."""
        length = int(self.headers.get("Content-Length") or 0)
        m = re.match(r"/([^/]+/[^/]+?)\.git/", url.path)
        full = m.group(1) if m else ""
        push = url.path.endswith("/git-receive-pack") or "service=git-receive-pack" in url.query
        user = ""
        if full in STATE["private"] or push:
            auth = self.headers.get("Authorization") or ""
            token = ""
            if auth.startswith("Basic "):
                with suppress(ValueError):
                    token = base64.b64decode(auth[6:]).decode().split(":", 1)[-1]
            given = STATE["repo_tokens"].get(token) or {}
            if given.get("repo") != full:
                self.rfile.read(length)
                self.send_response(401)
                self.send_header("WWW-Authenticate", 'Basic realm="GitHub"')
                self.send_header("Content-Length", "0")
                self.end_headers()
                return
            if push and (given.get("contents") != "write" or contents_of(given.get("installation")) != "write"):
                self.rfile.read(length)
                said = f"Permission to {full}.git denied to flowline-app[bot].".encode()
                self.send_response(403)
                self.send_header("Content-Type", "text/plain")
                self.send_header("Content-Length", str(len(said)))
                self.end_headers()
                self.wfile.write(said)
                return
            with LOCK:
                STATE["git_auth"].append({"repo": full, "token": token})
                if push and url.path.endswith("/git-receive-pack"):
                    STATE["pushes"].append({"repo": full, "token": token})
            user = "x-access-token" if push else ""
        env = {**GIT_ENV, "REMOTE_USER": user, "GIT_PROJECT_ROOT": GIT_ROOT, "GIT_HTTP_EXPORT_ALL": "1", "PATH_INFO": unquote(url.path),
               "QUERY_STRING": url.query, "REQUEST_METHOD": self.command, "CONTENT_LENGTH": str(length),
               "CONTENT_TYPE": self.headers.get("Content-Type") or "",
               "HTTP_CONTENT_ENCODING": self.headers.get("Content-Encoding") or "",
               "GIT_PROTOCOL": self.headers.get("Git-Protocol") or ""}
        said = subprocess.run(["git", "http-backend"], input=self.rfile.read(length), env=env,
                              capture_output=True).stdout
        if push and url.path.endswith("/git-receive-pack"):
            follow_heads(full)
        head, _, body = said.partition(b"\r\n\r\n")
        rows = dict(r.split(": ", 1) for r in head.decode().split("\r\n") if ": " in r)
        self.send_response(int(rows.pop("Status", "200").split()[0]))
        for name, value in rows.items():
            self.send_header(name, value)
        self.send_header("Content-Length", str(len(body)))
        self.end_headers()
        self.wfile.write(body)

    def _repo_token(self, inst, body):
        """A token for the repositories and permissions asked, or GitHub's 422."""
        if inst not in STATE["installations"]:
            return self._send(404, {"message": "Not Found"})
        wanted = (body.get("permissions") or {}).get("contents", "")
        held = contents_of(inst)
        if (wanted == "write" and held != "write") or (wanted == "read" and held == "none"):
            return self._send(422, {"message": NOT_GRANTED})
        names = body.get("repositories") or []
        found = [known_repo(n) for n in names]
        if not names or not all(found):
            return self._send(422, {"message": NOT_IN_IT})
        token = f"ghs_stub{next(MINTS)}_{inst}_{wanted}"
        STATE["minted"].append({"installation": inst, "repositories": names, "contents": wanted, "token": token})
        for full in found:
            STATE["repo_tokens"][token] = {"repo": full, "contents": wanted, "installation": inst}
        expires = (datetime.now(timezone.utc) + timedelta(hours=1)).strftime("%Y-%m-%dT%H:%M:%SZ")
        return self._send(201, {"token": token, "expires_at": expires, "repository_selection": "selected",
                                "permissions": {"contents": wanted, "metadata": "read"}})

    def _fault(self, method, path):
        # A gate-set failure: the next `times` calls matching method and path
        # answer `status` (a 5xx to retry on, a 403 for a missing permission).
        for f in STATE["faults"]:
            if f["times"] > 0 and f["status"] and f["method"] == method and re.fullmatch(f["path"], path):
                f["times"] -= 1
                return f
        return None

    def do_GET(self):
        url = urlparse(self.path)
        if ".git/" in url.path:
            return self._git(url)
        q = {k: v[0] for k, v in parse_qs(url.query).items()}
        # A delay fault (status 0) holds the call, outside the lock, then
        # answers normally: a review slower than its claim.
        with LOCK:
            slow = next((f for f in STATE["faults"] if f["times"] > 0 and f["status"] == 0
                         and f["method"] == "GET" and re.fullmatch(f["path"], url.path)), None)
            if slow:
                slow["times"] -= 1
        if slow:
            time.sleep(slow.get("delay", 0))
        with LOCK:
            STATE["calls"].append(("GET", url.path, self._token()))
            if url.path == "/_stub/state":
                return self._send(200, STATE)
            fault = self._fault("GET", url.path)
            if fault:
                return self._send(fault["status"], {"message": "stub fault"})
            # What people said on a pull request: its reviews, and its comments on lines.
            m = re.fullmatch(r"/repos/([^/]+/[^/]+)/pulls/(\d+)/(reviews|comments)", url.path)
            if m:
                rows = [s for s in STATE["said"] if s["repo"] == m.group(1)
                        and s["number"] == int(m.group(2)) and ("path" in s) == (m.group(3) == "comments")]
                return self._send(200, [{k: v for k, v in s.items() if k not in ("repo", "number")} for s in rows])
            # A pull request and its changed files, from the gate's "pulls".
            m = re.fullmatch(r"/repos/([^/]+/[^/]+)/pulls/(\d+)", url.path)
            if m:
                pr = STATE["pulls"].get(f"{m.group(1)}#{m.group(2)}")
                return self._send(200, pr["pull"]) if pr else self._send(404, {"message": "Not Found"})
            m = re.fullmatch(r"/repos/([^/]+/[^/]+)/commits/([^/]+)/(check-runs|status)", url.path)
            if m:
                return self._send(*head_checks(m.group(1), m.group(2), m.group(3)))
            m = re.fullmatch(r"/repos/([^/]+/[^/]+)/pulls/(\d+)/files", url.path)
            if m:
                pr = STATE["pulls"].get(f"{m.group(1)}#{m.group(2)}")
                if not pr:
                    return self._send(404, {"message": "Not Found"})
                per = int(q.get("per_page", "30"))
                page = int(q.get("page", "1"))
                return self._send(200, pr["files"][(page - 1) * per:page * per])
            if url.path == "/user/installations":
                rows = [{"id": i, "account": {"login": "stub-org", "avatar_url": ""}, "permissions": permissions_of(i)}
                        for i in STATE["installations"]]
                return self._send(200, {"installations": rows})
            m = re.fullmatch(r"/app/installations/(\d+)", url.path)
            if m:
                if int(m.group(1)) not in STATE["installations"]:
                    return self._send(404, {"message": "Not Found"})
                return self._send(200, {"id": int(m.group(1)), "account": {"login": "stub-org"},
                                        "permissions": permissions_of(m.group(1))})
            if url.path == "/installation/repositories":
                rows = [{"full_name": r, "private": False, "description": "stub",
                         "open_issues_count": sum(1 for i in STATE["repos"][r].values() if i.get("state") == "open")}
                        for r in sorted(STATE["repos"])]
                return self._send(200, {"repositories": rows if q.get("page", "1") == "1" else []})
            m = re.fullmatch(r"/repos/([^/]+/[^/]+)/issues", url.path)
            if m:
                items = STATE["repos"].get(m.group(1))
                if items is None:
                    return self._send(404, {"message": "Not Found"})
                since = q.get("since", "")
                rows = sorted((i for i in items.values() if i["updated_at"] >= since),
                              key=lambda i: (i["updated_at"], i["number"]))
                return self._send(200, rows if q.get("page", "1") == "1" else [])
            # The pull requests opened through POST, by head ("owner:branch") and state.
            m = re.fullmatch(r"/repos/([^/]+/[^/]+)/pulls", url.path)
            if m:
                if m.group(1) not in STATE["repos"] and bare_git(m.group(1), "rev-parse", "--git-dir") is None:
                    return self._send(404, {"message": "Not Found"})
                head = q.get("head", "").split(":", 1)[-1]
                rows = [p["pull"] for k, p in sorted(STATE["pulls"].items()) if k.startswith(m.group(1) + "#")
                        and p["pull"].get("made") and (not head or p["pull"]["head"].get("ref") == head)
                        and q.get("state", "open") in ("all", p["pull"]["state"])]
                return self._send(200, rows)
            m = re.fullmatch(r"/users/([^/]+)", url.path)
            if m:
                return self._send(200, {"login": unquote(m.group(1)), "id": 41, "type": "Bot"})
            if url.path == "/search/issues":
                # Title search over the stub's issues, enough for the GitHub page's search box.
                words = [w for w in q.get("q", "").split() if ":" not in w]
                repos = [w[5:] for w in q.get("q", "").split() if w.startswith("repo:")]
                rows = [i for r, items in STATE["repos"].items() if not repos or r in repos
                        for i in items.values()
                        if all(w.lower() in i["title"].lower() for w in words)]
                return self._send(200, {"total_count": len(rows), "incomplete_results": False, "items": rows})
            m = re.fullmatch(r"/repos/([^/]+/[^/]+)/issues/(\d+)/sub_issues", url.path)
            if m:
                return self._send(200, [])
            m = re.fullmatch(r"/repos/([^/]+/[^/]+)/issues/(\d+)", url.path)
            if m:
                item = STATE["repos"].get(m.group(1), {}).get(int(m.group(2)))
                return self._send(200, item) if item else self._send(404, {"message": "Not Found"})
            m = re.fullmatch(r"/repos/([^/]+/[^/]+)", url.path)
            if m and (m.group(1) in STATE["repos"] or bare_git(m.group(1), "rev-parse", "--git-dir") is not None):
                return self._send(200, {"full_name": m.group(1), "allow_merge_commit": True,
                                        "allow_squash_merge": True, "allow_rebase_merge": True})
        return self._send(404, {"message": f"stub: no route for GET {url.path}"})

    def do_POST(self):
        url = urlparse(self.path)
        if ".git/" in url.path:
            return self._git(url)
        body = self._body()
        if url.path == "/v1/messages":
            # The model, for a run's door: the key that reached it, and the trouble a refused one is.
            key = self.headers.get("x-api-key") or ""
            with LOCK:
                STATE["model_keys"].append(key)
            if not key or "refused" in key:
                return self._send(401, {"type": "error", "error": {"type": "authentication_error"}})
            return self._send(200, {"id": "msg_stub", "type": "message", "content": []})
        with LOCK:
            STATE["calls"].append(("POST", url.path, self._token()))
            if url.path == "/_stub/reset":
                STATE["installations"] = list(body.get("installations") or [])
                STATE["repos"] = {}
                for repo, items in (body.get("repos") or {}).items():
                    STATE["repos"][repo] = {int(i["number"]): i for i in items}
                STATE["next_number"] = 1000
                STATE["calls"] = []
                STATE["labels"] = {}
                STATE["pulls"] = {}
                STATE["faults"] = []
                STATE["reviews"] = []
                STATE["said"] = []
                STATE["contents"] = {str(k): v for k, v in (body.get("contents") or {}).items()}
                STATE["private"] = []
                STATE["minted"] = []
                STATE["repo_tokens"] = {}
                STATE["git_auth"] = []
                STATE["pushes"] = []
                STATE["comments"] = []
                STATE["merges"] = []
                STATE["pull_rules"] = []
                return self._send(200, {"ok": True})
            # {"installation": 4949, "contents": "read"}: what it has accepted from now on.
            # {"repo", "number"}: the issue closed on GitHub, as a person or a merge closes it.
            if url.path == "/_stub/close":
                stamp = datetime.now(timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ")
                close_item(STATE["repos"].get(body["repo"], {}).get(int(body["number"])), stamp)
                return self._send(200, {"ok": True})
            # A person's review or line comment, as GitHub keeps it: {"repo", "number", "login",
            # "association", "body", and "state" for a review or "path" and "line" for a comment}.
            if url.path == "/_stub/said":
                when = f"2026-12-25T00:00:{len(STATE['said']):02d}Z"
                row = {"repo": body["repo"], "number": int(body["number"]), "body": body["body"],
                       "user": {"login": body["login"], "type": body.get("type", "User")},
                       "author_association": body["association"]}
                if "path" in body:
                    row.update({"path": body["path"], "line": body["line"], "position": body.get("position", 1),
                                "created_at": when})
                else:
                    row.update({"state": body["state"], "submitted_at": when})
                STATE["said"].append(row)
                return self._send(201, {"ok": True})
            # {"repo", "title", "checks": [{"name", "conclusion"}], "statuses": [{"context", "state"}],
            # "pending_reads", "unreadable", "mergeable_state", "refuse": {"status", "message"}}: for
            # the pull request opened later with that title. A check answers in_progress until it
            # has been read pending_reads times.
            if url.path == "/_stub/pull_rules":
                STATE["pull_rules"].append(body)
                return self._send(200, {"ok": True})
            if url.path == "/_stub/contents":
                STATE["contents"][str(body["installation"])] = body["contents"]
                return self._send(200, {"ok": True})
            # Add or replace pull requests without dropping the rest:
            # {"pulls": [{"repo", "number", "head_sha", "state", "files"}]}.
            if url.path == "/_stub/pulls":
                for p in body.get("pulls") or []:
                    key = f"{p['repo']}#{p['number']}"
                    STATE["pulls"][key] = {"pull": {
                        "number": p["number"], "state": p.get("state", "open"),
                        "title": p.get("title", "PR"), "body": p.get("body", ""),
                        "head": {"sha": p.get("head_sha", "sha-1")},
                        "html_url": f"https://github.com/{p['repo']}/pull/{p['number']}",
                    }, "files": p.get("files") or []}
                    # Its head in the bare copy, if there is one: the commit named, else main's.
                    sha = bare_git(p["repo"], "rev-parse", "--verify", "-q", str(p.get("head_sha", "")) + "^{commit}")
                    sha = sha or bare_git(p["repo"], "rev-parse", "--verify", "-q", "refs/heads/main")
                    if sha:
                        bare_git(p["repo"], "update-ref", f"refs/pull/{p['number']}/head", sha)
                return self._send(200, {"ok": True})
            # {"full_name": "org/name", "files": {"README.md": "..."}}, made anew each time.
            if url.path == "/_stub/git":
                head = make_repo(body["full_name"], body["files"])
                if body.get("private") and body["full_name"] not in STATE["private"]:
                    STATE["private"].append(body["full_name"])
                return self._send(200, {"head": head})
            if url.path == "/_stub/fault":
                STATE["faults"].append({"method": body["method"], "path": body["path"],
                                        "status": int(body.get("status", 0)), "times": int(body.get("times", 1)),
                                        "delay": float(body.get("delay", 0)), "after": bool(body.get("after"))})
                return self._send(200, {"ok": True})
            fault = self._fault("POST", url.path)
            if fault and not fault["after"]:
                return self._send(fault["status"], {"message": "stub fault"})
            # A pull request opened; a fault with "after" opens it and loses the reply.
            m = re.fullmatch(r"/repos/([^/]+/[^/]+)/pulls", url.path)
            if m:
                status, said = open_pull(m.group(1), body)
                return self._send(fault["status"], {"message": "stub fault"}) if fault else self._send(status, said)
            if url.path == "/login/oauth/access_token":
                return self._send(200, {"access_token": "stub-user-token", "token_type": "bearer"})
            m = re.fullmatch(r"/app/installations/(\d+)/access_tokens", url.path)
            if m and (body.get("repositories") or body.get("permissions")):
                return self._repo_token(int(m.group(1)), body)
            if m:
                return self._send(201, {"token": f"stub-install-token-{m.group(1)}",
                                        "expires_at": "2099-01-01T00:00:00Z"})
            # A comment on an issue or a PR, kept with the token that wrote it so a gate reads
            # every one; 404 for an issue or a PR the stub does not hold, as GitHub answers.
            m = re.fullmatch(r"/repos/([^/]+/[^/]+)/issues/(\d+)/comments", url.path)
            if m:
                repo, number = m.group(1), int(m.group(2))
                if number not in STATE["repos"].get(repo, {}) and f"{repo}#{number}" not in STATE["pulls"]:
                    return self._send(404, {"message": "Not Found"})
                cid = len(STATE["comments"]) + 1
                STATE["comments"].append({"repo": repo, "number": number, "id": cid,
                                          "body": str(body.get("body") or ""), "token": self._token()})
                return self._send(201, {"id": cid, "body": body.get("body"),
                                        "html_url": f"https://github.com/{repo}/issues/{number}#issuecomment-{cid}"})
            # Labels on an issue or a PR (GitHub numbers both as issues); the
            # stub keeps them per repo and number, so a gate reads the result.
            m = re.fullmatch(r"/repos/([^/]+/[^/]+)/issues/(\d+)/labels", url.path)
            if m:
                key = f"{m.group(1)}#{m.group(2)}"
                held = STATE["labels"].setdefault(key, [])
                for name in body.get("labels") or []:
                    if name not in held:
                        held.append(name)
                return self._send(200, [{"name": n} for n in held])
            m = re.fullmatch(r"/repos/([^/]+/[^/]+)/labels", url.path)
            if m:
                made = STATE["labels"].setdefault(m.group(1) + ":repo", [])
                if body.get("name") in made:
                    return self._send(422, {"message": "Validation Failed"})
                made.append(body.get("name"))
                return self._send(201, {"name": body.get("name"), "color": body.get("color")})
            # A pull request review, refused (422) when a comment names a line the
            # diff does not add, as GitHub does.
            m = re.fullmatch(r"/repos/([^/]+/[^/]+)/pulls/(\d+)/reviews", url.path)
            if m:
                pr = STATE["pulls"].get(f"{m.group(1)}#{m.group(2)}")
                if not pr:
                    return self._send(404, {"message": "Not Found"})
                allowed = {f["filename"]: added_lines(f.get("patch")) for f in pr["files"]}
                for c in body.get("comments") or []:
                    if c.get("line") not in allowed.get(c.get("path"), set()):
                        return self._send(422, {"message": "Unprocessable Entity",
                                                "errors": ["Line could not be resolved"]})
                rid = len(STATE["reviews"]) + 1
                STATE["reviews"].append({"repo": m.group(1), "number": int(m.group(2)), "id": rid,
                                         "event": body.get("event"), "commit_id": body.get("commit_id"),
                                         "body": body.get("body"), "comments": body.get("comments") or []})
                return self._send(200, {"id": rid, "state": "COMMENTED",
                                        "html_url": f"https://github.com/{m.group(1)}/pull/{m.group(2)}#pullrequestreview-{rid}"})
            m = re.fullmatch(r"/repos/([^/]+/[^/]+)/issues", url.path)
            if m:
                repo = m.group(1)
                STATE["repos"].setdefault(repo, {})
                number = STATE["next_number"]
                STATE["next_number"] += 1
                item = issue_item(repo, number, str(body.get("title") or ""), "open",
                                  "2026-09-01T00:00:00Z")
                item["body"] = str(body.get("body") or "")
                STATE["repos"][repo][number] = item
                return self._send(201, item)
        return self._send(404, {"message": f"stub: no route for POST {url.path}"})

    def do_PATCH(self):
        # The app's one write-back: PATCH /repos/{r}/issues/{n} with a state.
        url = urlparse(self.path)
        body = self._body()
        with LOCK:
            STATE["calls"].append(("PATCH", url.path, self._token()))
            m = re.fullmatch(r"/repos/([^/]+/[^/]+)/issues/(\d+)", url.path)
            if m:
                item = STATE["repos"].get(m.group(1), {}).get(int(m.group(2)))
                if not item:
                    return self._send(404, {"message": "Not Found"})
                state = str(body.get("state") or item["state"])
                stamp = datetime.now(timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ")
                item["state"] = state
                item["updated_at"] = stamp
                item["closed_at"] = stamp if state == "closed" else None
                return self._send(200, item)
        return self._send(404, {"message": f"stub: no route for PATCH {url.path}"})

    def do_PUT(self):
        url = urlparse(self.path)
        body = self._body()
        with LOCK:
            STATE["calls"].append(("PUT", url.path, self._token()))
            fault = self._fault("PUT", url.path)
            if fault:
                return self._send(fault["status"], {"message": "stub fault"})
            m = re.fullmatch(r"/repos/([^/]+/[^/]+)/pulls/(\d+)/merge", url.path)
            if m:
                return self._send(*merge_pull(m.group(1), int(m.group(2)), body, self._token()))
        return self._send(404, {"message": f"stub: no route for PUT {url.path}"})

    def do_DELETE(self):
        url = urlparse(self.path)
        with LOCK:
            STATE["calls"].append(("DELETE", url.path, self._token()))
            m = re.fullmatch(r"/repos/([^/]+/[^/]+)/issues/(\d+)/labels/(.+)", url.path)
            if m:
                held = STATE["labels"].get(f"{m.group(1)}#{m.group(2)}", [])
                name = unquote(m.group(3))
                if name not in held:
                    return self._send(404, {"message": "Label does not exist"})
                held.remove(name)
                return self._send(200, [{"name": n} for n in held])
        return self._send(404, {"message": f"stub: no route for DELETE {url.path}"})


def main():
    port = int(sys.argv[1]) if len(sys.argv) > 1 else 8099
    host = sys.argv[2] if len(sys.argv) > 2 else "127.0.0.1"
    signal.signal(signal.SIGTERM, lambda *_: sys.exit(0))  # so that a stopped stub clears its folder
    server = ThreadingHTTPServer((host, port), Handler)
    print(f"github stub listening on http://{host}:{port}", flush=True)
    server.serve_forever()


if __name__ == "__main__":
    main()
