#!/usr/bin/env python3
"""What only several pods can show: a session, a write and a limit hold across
pods, each scheduled function's turn is one pod's and moves when that pod
dies, and nothing is lost when every pod is replaced. Usage: cluster_gate.py
[base_url], with FLOWLINE_GATE_KUBECTL naming a kubectl bound to the app."""
import base64
import json
import os
import re
import subprocess
import sys
import threading
import time
import urllib.error
import uuid

import webhook_gate as wg
from webhook_gate import check, req, walker

KUBECTL = os.environ.get("FLOWLINE_GATE_KUBECTL") or ""
SELECTOR = "app.kubernetes.io/name=flowline"
RUNNER = "services.agents.runner.run_ai_reviews"
SYNC = "services.github.schedule.sync_connected_workspaces"
# The periods the two functions are compiled with, and how long kubeschedule
# holds a turn whose pod ended mid run (its hold_seconds).
PERIOD = {RUNNER: 5.0, SYNC: 10.0}
HOLD_SECONDS = 30


def kubectl(*args):
    done = subprocess.run([KUBECTL, *args], capture_output=True, text=True)
    return done.returncode, done.stdout


def ready_pods():
    code, out = kubectl("get", "pods", "-l", SELECTOR, "-o", "json")
    if code != 0:
        return []
    found = []
    for pod in json.loads(out).get("items", []):
        if pod["metadata"].get("deletionTimestamp"):
            continue
        states = pod.get("status", {}).get("containerStatuses") or []
        if states and all(s.get("ready") for s in states):
            found.append(pod["metadata"]["name"])
    return sorted(found)


def settle(wanted=2, seconds=120):
    """Wait until the app's pods are the ready ones and no other: a pod that
    is ending still holds its turns until it is gone."""
    deadline = time.time() + seconds
    while time.time() < deadline:
        code, out = kubectl("get", "pods", "-l", SELECTOR, "-o", "json")
        names = sorted(p["metadata"]["name"] for p in json.loads(out).get("items", [])) if code == 0 else []
        if len(names) >= wanted and names == ready_pods():
            return True
        time.sleep(1)
    return False


def turns_settle(seconds=HOLD_SECONDS + 20):
    """Wait until living pods hold both turns: a pod killed mid turn keeps
    its Lease for hold_seconds. The seconds waited, or None."""
    began = time.time()
    while time.time() - began < seconds:
        pods, held = set(ready_pods()), leases()
        if all(name in held and held[name]["holder"] in pods for name in (RUNNER, SYNC)):
            return round(time.time() - began, 1)
        time.sleep(1)
    return None


def restarts():
    code, out = kubectl("get", "pods", "-l", SELECTOR, "-o", "json")
    if code != 0:
        return {}
    return {p["metadata"]["name"]: sum(s.get("restartCount", 0) for s in p.get("status", {}).get("containerStatuses") or [])
            for p in json.loads(out).get("items", [])}


def leases():
    """Each scheduled function's Lease: who holds it, when its last turn
    began, and whether one runs."""
    code, out = kubectl("get", "lease", "-l", "app.kubernetes.io/managed-by=kubeschedule", "-o", "json")
    found = {}
    if code != 0:
        return found
    for lease in json.loads(out).get("items", []):
        notes = lease["metadata"].get("annotations") or {}
        found[notes.get("kubeschedule.neojac/function", "")] = {
            "holder": lease.get("spec", {}).get("holderIdentity", ""),
            "ran": float(notes.get("kubeschedule.neojac/ran-at") or 0),
            "running": notes.get("kubeschedule.neojac/running") == "1",
        }
    return found


def me():
    try:
        return req(wg.BASE, "GET", "/__jac/auth/me")[0]
    except (urllib.error.URLError, OSError):
        return 0


def processes_answering(calls=40):
    """How many processes answer /metrics: their start times, and whether a
    counter that only grows in one process (its CPU seconds) ever went back,
    which takes two. Pods started in the same instant share a start time."""
    password = os.environ.get("GRAFANA_ADMIN_PASSWORD", "ci-grafana")
    auth = "Basic " + base64.b64encode(f"admin:{password}".encode()).decode()
    starts, went_back, last = set(), 0, None
    for _ in range(calls):
        status, raw = req(wg.BASE, "GET", "/metrics", headers={"Authorization": auth}, auth=False)
        text = raw.decode(errors="replace")
        began = re.search(r"^process_start_time_seconds (\S+)", text, re.M)
        cpu = re.search(r"^process_cpu_seconds_total (\S+)", text, re.M)
        if status != 200 or not began or not cpu:
            continue
        starts.add(began.group(1))
        if last is not None and float(cpu.group(1)) < last:
            went_back += 1
        last = float(cpu.group(1))
    return starts, went_back


def shared_suite():
    """Every call goes to whichever pod the Service picks, so these pass only
    when the pods share accounts, the graph and the limits."""
    starts, went_back = processes_answering()
    check("pods: more than one process answers through the Service", len(starts) >= 2 or went_back > 0,
          (starts, went_back))

    wg.login("cluster")
    answers = [me() for _ in range(30)]
    check("accounts: a session made on one pod is known on every call", answers.count(200) == 30, answers)

    tag = uuid.uuid4().hex[:8]
    project = walker("SaveProject", {"name": f"Cluster {tag}"})
    project_id = project.get("id") or project.get("__jid") or ""
    seen = []
    for i in range(6):
        made = walker("CreateTask", {"title": f"Cluster task {tag} #{i}", "project_id": project_id})
        if not made.get("id"):
            seen.append(("create", i, made))
            continue
        for _ in range(4):
            listed = walker("ListTasks", {"scope": "all", "q": f"Cluster task {tag}", "page_size": 50})
            if listed.get("total") != i + 1:
                seen.append((i + 1, listed.get("total")))
    check("graph: a task written through one pod is read on the next call, 24 reads", not seen, seen)

    # 10 registrations from one client address in 15 minutes, whatever pod
    # takes each. Two pods that counted apart would let up to 20 through.
    client = "10." + ".".join(str(b) for b in uuid.uuid4().bytes[:3])
    taken = []
    for i in range(13):
        name = f"cl-{tag}-{i}"
        status, _ = req(wg.BASE, "POST", "/__jac/auth/register", {"username": name, "password": f"Ci-{tag}-Xy7!"},
                        headers={"X-Gate-Client": client}, auth=False)
        taken.append(status)
    accepted = sum(1 for s in taken if s in (200, 201))
    check("limits: 13 registrations from one address, 10 accepted across the pods", accepted == 10, taken)
    return tag


def turns_suite():
    """Each function has one Lease, and a turn begins once a period however
    many pods ask for it."""
    watch, began = 45, time.time()
    turns = {RUNNER: [], SYNC: []}
    holders = {RUNNER: set(), SYNC: set()}
    while time.time() - began < watch:
        for name, lease in leases().items():
            if name in turns:
                holders[name].add(lease["holder"])
                if lease["ran"] and (not turns[name] or turns[name][-1] != lease["ran"]):
                    turns[name].append(lease["ran"])
        time.sleep(0.5)
    pods = set(ready_pods())
    for name, label in ((RUNNER, "the AI runner"), (SYNC, "the GitHub sync")):
        gaps = [round(b - a, 2) for a, b in zip(turns[name], turns[name][1:])]
        expected = watch / PERIOD[name]
        check(f"turns: {label} has a Lease held by the app's pods", bool(holders[name]) and holders[name] <= pods,
              (holders[name], pods))
        check(f"turns: {label} began about {expected:.0f} turns in {watch} s",
              expected - 2 <= len(turns[name]) <= expected + 2, (len(turns[name]), gaps))
        check(f"turns: {label} never began two turns inside one period",
              all(g >= PERIOD[name] - 0.05 for g in gaps), gaps)


def holder_dies_suite():
    """The pod that holds the runner's turns is killed. Another pod takes the
    next turn, and calls go on being answered meanwhile."""
    before = leases().get(RUNNER) or {}
    victim = before.get("holder", "")
    if not check("holder: the runner's Lease names a pod", bool(victim), before):
        return
    answers, stop = [], [False]

    def ask():
        while not stop[0]:
            answers.append(me())
            time.sleep(0.25)

    asker = threading.Thread(target=ask, daemon=True)
    asker.start()
    kubectl("delete", "pod", victim, "--grace-period=0", "--force")
    killed = time.time()
    taken = None
    deadline = killed + HOLD_SECONDS + PERIOD[RUNNER] + 15
    while time.time() < deadline:
        now = leases().get(RUNNER) or {}
        if now.get("holder") and now["holder"] != victim and now.get("ran", 0) > before.get("ran", 0):
            taken = (now["holder"], round(time.time() - killed, 1))
            break
        time.sleep(0.5)
    time.sleep(3)
    stop[0] = True
    asker.join()
    check("holder: another pod takes the runner's next turn", taken is not None, leases().get(RUNNER))
    if taken:
        print(f"     the next turn was taken by {taken[0]} {taken[1]} s after the kill")
    failed = [a for a in answers if a != 200]
    print(f"     {len(answers)} calls while the pod was killed and replaced, {len(failed)} not answered {failed[:8]}")
    check("holder: the session is still known afterwards", me() == 200)
    check("holder: the Deployment is back to two ready pods", settle(), ready_pods())


def replaced_suite(tag):
    """Every pod is replaced by a rollout. The session, the tasks and the
    turns are all still there, and the calls made meanwhile are counted."""
    old = set(ready_pods())
    answers, stop = [], [False]

    def ask():
        while not stop[0]:
            answers.append(me())
            time.sleep(0.1)

    # Two callers, ten calls a second each, for as long as the rollout takes.
    askers = [threading.Thread(target=ask, daemon=True) for _ in range(2)]
    for asker in askers:
        asker.start()
    began = time.time()
    kubectl("rollout", "restart", "deployment/flowline")
    code, _ = kubectl("rollout", "status", "deployment/flowline", "--timeout=240s")
    took = round(time.time() - began, 1)
    time.sleep(3)
    stop[0] = True
    for asker in askers:
        asker.join()
    new = set(ready_pods())
    check("rollout: every pod was replaced", code == 0 and len(new) >= 2 and not (old & new), (old, new))
    failed = [a for a in answers if a != 200]
    print(f"     the rollout took {took} s, with {len(answers)} calls made meanwhile")
    check("rollout: no call failed while the pods were replaced", not failed,
          f"{len(failed)} of {len(answers)}: {failed[:10]}")
    check("rollout: the session is still known", me() == 200)
    listed = walker("ListTasks", {"scope": "all", "q": f"Cluster task {tag}", "page_size": 50})
    check("rollout: the six tasks are still there", listed.get("total") == 6, listed.get("total"))
    settle()
    deadline, held = time.time() + 60, {}
    while time.time() < deadline:
        held = {name: lease["holder"] for name, lease in leases().items()}
        if held and all(h in new for h in held.values()):
            break
        time.sleep(1)
    check("rollout: the new pods hold the turns", bool(held) and all(h in new for h in held.values()), (held, new))


def main() -> int:
    if not check("server ready within timeout", wg.wait_ready()):
        return 2
    tag = shared_suite()
    if not KUBECTL:
        print("skip turns, holder and rollout: they need FLOWLINE_GATE_KUBECTL")
    else:
        check("pods: two ready pods and none ending", settle(), ready_pods())
        waited = turns_settle()
        check("turns: living pods hold both Leases", waited is not None, leases())
        print(f"     waited {waited} s for that")
        counted = restarts()
        turns_suite()
        holder_dies_suite()
        replaced_suite(tag)
        print(f"     container restarts before the kill and the rollout: {counted}")
    print("cluster gate: " + ("PASS" if not wg.FAILS else f"FAIL ({len(wg.FAILS)})"))
    return 1 if wg.FAILS else 0


if __name__ == "__main__":
    sys.exit(main())
