#!/usr/bin/env python3
"""Playwright smoke against a running server: read the landing page as a
visitor (its three sections, the line Flowline's, a footer of links only, no
stand-in text), sign up, walk setup's four steps (the first gives every
workspace the Software team flow line, Back keeps it, GitHub, the agents and the
tests each skipped), land on the board with the create dialog open, see Getting
started tick what is true, hidden and shown again, create a task from the board's New task button and see its card survive
a reload, see the GitHub and AI columns stay away until each can fill
and the title column stop at its cap, see step headers carry no fill, name
their step a size above the rows' titles over rows indented under it, and an empty step stand as its header alone, which takes a dropped task (the drag is
sent as drag events, the one step that is not a real click or keystroke), see the
step line stay pinned while the board scrolls, mark the step in view and jump
to a step on a click, see a row keep its move arrow for hover and keyboard
focus, draw its checklist as a ring and name its step's role, see the
task sheet dock beside the
list with no column under it and cover the board behind a scrim in a
smaller window,
delete a second task only once its question is answered, see the
sidebar's open count follow a move to Done and back,
check the pages read the account once and mount after the board on
the cached workspace until a roster write drops it, open Settings with ⌘,
and walk its sections, turn on AI on the Agents page,
find an agent for each role, off, each with a skill file of its own, edit one,
keep the edit while another page is open, save it without losing another's
edit, replace it from a file, download it and go back to Flowline's version, on
a phone one side at a time, find the keys, the limit and Ready for agents on the
Agents page's Settings tab where every key button lands, pause the agents and
resume them, open a project's own Settings tab from Settings › Projects and
find its repositories, their switches, Runs on its own, Rename and Archive
there, name a project's main repository, see each role
name its agent and the Overview count the week's runs by agent, see a role drawn dashed while its agent codes a task,
follow a coding run on the task sheet (stood in: the gated server has no
sandbox host),
open the chat from the Chat button at the top right of each page's header,
docked beside the page, and as a phone's full-height sheet, and see "Starting the agent" give way to the answer (stood
in: the gated server has no sandbox host), make an MCP
access token in Settings and see it answer until revoked, land
on GitHub's install redirect and check the page finishes it with exactly one
callback, save two filter sets on the board, rename one and read both back,
read the flow line's count of roles beside its key, find the flow line set by
Flowline with nothing to edit and a step that opens its work and a row the
task sheet, find Settings' roles set by Flowline, each beside the
steps it owns and none to edit, and People's old address on General, see the roadmap
open on the weeks that hold its work with no people on its bars, each bar
carrying its title, a late one hatched only past its due date and today an ink
pill over a line behind them, change its size and fit it again from an empty
window, open the Overview with a task waiting on review and a blocked one, read
its first sentence, its figures as cards and one Throughput card that ends with
the worklist,
then fail its load three ways and read what the panel says, press around
every control of every page on a phone and find 44 by 44 px, and last add a
second project and see a page opened before one is picked draw and New task
open. Every step is a real click or keystroke, so a dead button fails here.
Usage: browser_gate.py [base_url] [stub_url]"""
import json
import os
import re
import sys
import time
import urllib.parse
import urllib.request
import uuid
from datetime import date, timedelta

from playwright.sync_api import expect, sync_playwright

BASE = (sys.argv[1] if len(sys.argv) > 1 else "http://localhost:8000").rstrip("/")
STUB = (sys.argv[2] if len(sys.argv) > 2 else "http://127.0.0.1:8099").rstrip("/")
INSTALLATION = 4242
STEP_TIMEOUT_MS = 45_000
# A walker is served at /__jac/spawn/<space>/<module>/<name>.
SPACE = "api"
MODULES = {
    "AddChecklistItem": "services.tasks.tasks",
    "AddRepo": "services.roster.roster",
    "BoardSnapshot": "services.board.board",
    "CompleteGithubInstall": "services.github.github",
    "CreateTask": "services.tasks.tasks",
    "DeleteTask": "services.tasks.tasks",
    "DrainGithubEvents": "services.github.events",
    "GetAiSettings": "services.agents.agents",
    "GetFlowLine": "services.flowlines.flowlines",
    "GetTask": "services.tasks.tasks",
    "GetWorkspace": "services.workspace.workspace",
    "ListAgents": "services.agents.crew",
    "ListProjects": "services.projects.projects",
    "ListRepos": "services.roster.roster",
    "ListRoles": "services.roster.roster",
    "ListTasks": "services.tasks.tasks",
    "MoveTask": "services.tasks.tasks",
    "SetMoveInfo": "services.tasks.tasks",
    "RemoveRepo": "services.roster.roster",
    "SaveAgent": "services.agents.crew",
    "UseAgent": "services.agents.crew",
    "SaveProviderKey": "services.agents.keys",
    "RemoveProviderKey": "services.agents.keys",
    "SaveProject": "services.projects.projects",
    "SetOnItsOwn": "services.projects.projects",
    "SetChecklistItem": "services.tasks.tasks",
    "SetRepoAutoIssue": "services.github.github",
    "StartGithubInstall": "services.github.github",
    "SyncGithub": "services.github.github",
    "UpdateTask": "services.tasks.tasks",
}
# A walker call as the signed-in browser makes it; gives the first report.
# Reports are a field of the walker where it declares them, else beside the fields.
CALL = """async ([url, body]) => {
    const r = await fetch(url, {
        method: "POST",
        headers: {"Content-Type": "application/json",
                  "Authorization": "Bearer " + localStorage.getItem("jac_token")},
        body: JSON.stringify({fields: body}),
    });
    const d = await r.json();
    const data = d.data || {};
    const reports = (data.fields && data.fields.reports) || data.reports || [];
    return reports.length ? reports[0] : null;
}"""


def spawn_url(name: str) -> str:
    return f"{BASE}/__jac/spawn/{SPACE}/{MODULES[name]}/{name}"


def called(url: str, name: str) -> bool:
    return url.endswith("/" + name)


def close_over_settings(page) -> None:
    """Esc on a dialog over the Settings window, until it is off the page: one still
    animating out takes the next Esc, and the window stays open."""
    page.keyboard.press("Escape")
    expect(page.locator("[role=dialog]:not([data-settings])")).to_have_count(0)


def on_top(page, name: str) -> None:
    """Wait until the dialog named `name` takes Escape: Radix makes a dialog the top layer a
    frame after it paints, and a layer still closing under it takes the next Esc until then."""
    page.wait_for_function("""n => {
        const all = [...document.querySelectorAll('[role=dialog]')];
        const it = all.find(d => (document.getElementById(d.getAttribute('aria-labelledby')) || {}).textContent === n);
        return !!it && it.style.pointerEvents === 'auto' && all.every(d => d === it || d.dataset.state === 'open');
    }""", arg=name)


def step(name: str) -> None:
    print(f"step  {name}", flush=True)


def settle(page, url_tail: str, title: str) -> None:
    # A hard navigation can fire more than once (an app page mounts twice on
    # a full load and repeats its redirect), which aborts the earlier document.
    # Act only on a document that survives a quiet moment.
    # page.url is a plain property: wait_for_url tracks a navigation and
    # raises ERR_ABORTED when the app's repeated redirect cancels it.
    deadline = time.time() + STEP_TIMEOUT_MS / 1000
    while not re.search(url_tail + "$", page.url):
        if time.time() > deadline:
            raise TimeoutError(f"still on {page.url}, expected {url_tail}")
        page.wait_for_timeout(250)
    for _ in range(20):
        token = uuid.uuid4().hex
        try:
            page.evaluate("t => { window.__gate_token = t; }", token)
            page.wait_for_timeout(1500)
            if page.evaluate("() => window.__gate_token") == token:
                break
        except Exception:
            page.wait_for_timeout(500)
    expect(page.get_by_text(title).filter(visible=True).first).to_be_visible()


TRANSIENT = ("ERR_ABORTED", "detached", "context was destroyed", "navigating")


def act(page, fn, tries: int = 3):
    # Retry an action the page replaced out from under us.
    for attempt in range(tries):
        try:
            return fn()
        except Exception as exc:
            if attempt == tries - 1 or not any(k in str(exc) for k in TRANSIENT):
                raise
            page.wait_for_timeout(1500)


# The one flow line setup gives every workspace (SETUP_TEMPLATE in constants.jac),
# in the board's order, and the steps the checks below move a task between.
FLOW = ["Incoming", "Ready", "Building", "Design", "In review", "Final check", "Done"]
FLOW_KINDS = ["start", "start", "active", "active", "handoff", "handoff", "done"]
FIRST, WORK, HANDOFF = "Incoming", "Building", "Final check"

SETUP_ROOM = """() => {
    const box = e => { const b = e.getBoundingClientRect(); return {x: b.left, y: b.top, right: b.right, bottom: b.bottom, width: b.width, height: b.height}; };
    const go = [...document.querySelectorAll('main button')].filter(b => b.innerText.trim() === 'Continue')[0];
    const main = document.querySelector('main');
    return {card: box(document.querySelector('[data-setup-card]')), go: box(go), main: box(main),
            sideways: document.documentElement.scrollWidth - innerWidth, height: innerHeight};
}"""


def setup_failed_once(page) -> None:
    # #270: a workspace that could not be read showed a blank form, where a
    # submit would rename it and add a second project.
    for name in ("ListProjects", "GetOrganization"):
        step(f"setup: {name} fails, so it says so with no form, and Try again brings the form")
        page.route(f"**/{name}", lambda route: route.fulfill(status=500, body="{}"))
        page.goto(f"{BASE}/setup")
        expect(page.get_by_text("Could not load your workspace", exact=True)).to_be_visible()
        expect(page.locator("main input")).to_have_count(0)
        # In setup's own card, not the red panel of a page that was working.
        expect(page.locator("main [data-load-failed=plain] h1")).to_have_text("Could not load your workspace")
        page.unroute(f"**/{name}")
        page.get_by_role("button", name="Try again", exact=True).click()
        expect(page.locator("[data-setup-card]")).to_be_visible()


def setup_card_once(page, email: str) -> None:
    # The client asked for setup in the middle of the page, with one flow line
    # and its roles given rather than chosen: one card, centred both ways from
    # sm up, that names the steps it will make in the board's order.
    step("setup: one card in the middle of the page, naming the steps it will make")
    expect(page.locator("[data-setup-steps] [data-setup-name]")).to_have_text(FLOW)
    expect(page.get_by_role("radio")).to_have_count(0)
    expect(page.get_by_placeholder("First name")).to_have_count(0)
    # #270: Design is a side step of Building, each step names its role, the
    # line says who set it, and nothing names a page that is gone.
    expect(page.locator("[data-setup-host]")).to_have_attribute("data-setup-step", "Design")
    expect(page.locator("[data-setup-host]")).to_have_attribute("data-setup-host", "Building")
    expect(page.locator("[data-setup-owner]")).to_have_text([
        "Anyone", "Product Engineer", "Model Pilot Engineer", "Architect", "Product Engineer",
        "Model Oversight Engineer", "Model Oversight Engineer"])
    rails = page.evaluate("""() => [...document.querySelectorAll('[data-setup-step]')].map(
        s => [...s.querySelectorAll('[data-setup-rail]')].map(r => r.dataset.setupRail).join(' '))""")
    assert rails == ["on", "on", "on", "on branch", "on", "on", ""], f"the line setup draws is {rails}"
    card = page.locator("[data-setup-card]")
    expect(card.locator("[data-set-by=flowline]")).to_be_visible()
    # #291 item 10: setup is four steps, named in the card, the first one current.
    stages = page.locator("[data-setup-stage]")
    named = [stages.nth(i).get_attribute("data-setup-stage") for i in range(stages.count())]
    assert named == ["workspace", "github", "agents", "tests"], f"setup names the steps {named}"
    setup_at(page, "workspace")
    expect(card).to_contain_text("You can add more projects later.")
    expect(page.locator("[data-setup-account]")).to_have_text(email)
    for width, height in ((1280, 900), (1920, 1080)):
        page.set_viewport_size({"width": width, "height": height})
        page.wait_for_timeout(300)
        room = page.evaluate(SETUP_ROOM)
        card, main = room["card"], room["main"]
        across = (card["x"] + card["right"]) / 2 - (main["x"] + main["right"]) / 2
        down = (card["y"] + card["bottom"]) / 2 - (main["y"] + main["bottom"]) / 2
        assert abs(across) <= 1 and abs(down) <= 40 and card["width"] <= 840, (
            f"at {width} px the card is {across:.0f} px across and {down:.0f} px down from the middle: {room}")

    step("setup: on a phone the card fills the width, with Continue above the fold")
    page.set_viewport_size({"width": 390, "height": 844})
    page.wait_for_timeout(300)
    room = page.evaluate(SETUP_ROOM)
    assert room["sideways"] <= 0 and room["go"]["bottom"] <= room["height"] and room["card"]["y"] < 100, (
        f"at 390 px the card and its button are {room}")
    short = page.evaluate(SHORT_TARGETS, None)
    assert short["seen"] >= 3 and not short["short"], f"setup's controls on a phone: {short}"
    page.set_viewport_size({"width": 1280, "height": 900})


def setup_at(page, name: str) -> None:
    """Setup shows the step `name`, and its stepper marks that step current."""
    expect(page.locator("[data-setup-card]")).to_have_attribute("data-setup-at", name)
    expect(page.locator("[data-setup-stage][aria-current=step]")).to_have_attribute("data-setup-stage", name)


def setup_steps_once(page) -> None:
    # #291 item 10: after the workspace come GitHub, the agents and the tests, each
    # one skippable, and Back comes back to the workspace without a second project.
    step("setup: GitHub comes next, and Back keeps the workspace without making a second project")
    setup_at(page, "github")
    expect(page.locator("[data-setup-github=connect]")).to_be_visible()
    expect(page.get_by_role("button", name="Connect GitHub", exact=True)).to_be_visible()
    page.locator("[data-setup-back]").click()
    setup_at(page, "workspace")
    expect(page.get_by_placeholder("Acme Robotics")).to_have_value("CI Org")
    page.get_by_placeholder("Website redesign").press("Enter")
    setup_at(page, "github")
    assert len(api(page, "ListProjects", {}) or []) == 1, "going back and on again made a second project"

    step("setup: GitHub and the agents skipped, then the tests skipped land on the board")
    page.get_by_role("button", name="Skip GitHub for now", exact=True).click()
    setup_at(page, "agents")
    expect(page.locator("[data-setup-agents=no-host]")).to_be_visible()
    expect(page.locator("[data-setup-agents]")).to_contain_text("This server can't run agents yet.")
    page.locator("[data-setup-act]").click()
    setup_at(page, "tests")
    expect(page.locator("[data-setup-tests=field]")).to_be_visible()
    expect(page.get_by_role("heading", name="Let Building test its change")).to_be_visible()
    expect(page.locator("#setup-tests")).to_have_attribute("placeholder", "npm test")
    page.get_by_role("button", name="Skip", exact=True).click()


def guide_items(page) -> list[list]:
    """The sidebar's Getting started items: each one's text and whether it is done."""
    return page.evaluate("""() => [...document.querySelectorAll('[data-guide] [data-guide-item]')].map(
        li => [li.innerText.replace(', done', '').trim(), li.dataset.done === 'true'])""")


def guide_once(page) -> None:
    # #291 item 11: Getting started ticks each item by what is true in the
    # workspace, its next item is a button, and Hide this list is kept on the account.
    step("guide: Getting started ticks the name and the task, and its button opens the next item")
    guide = page.locator("aside[aria-label=Navigation] [data-guide]")
    expect(guide).to_be_visible()
    expect(guide).to_contain_text("2 of 8")
    items = guide_items(page)
    assert items == [["Name the workspace", True], ["See how work moves", False], ["Add your first task", True],
                     ["Connect GitHub", False], ["Link a repository", False], ["Start your agents", False],
                     ["Let Building run tests", False], ["Watch a first run", False]], f"Getting started lists {items}"
    nxt = guide.locator("[data-guide-next]")
    expect(nxt).to_have_attribute("data-guide-next", "line")
    with page.expect_response(lambda r: called(r.url, "NoteGuide")):
        nxt.click()
    settle(page, "/flowlines", "Flow line")
    expect(guide).to_contain_text("3 of 8")
    expect(nxt).to_have_attribute("data-guide-next", "github")

    step("guide: Hide this list is kept over a reload, and the workspace menu brings it back")
    with page.expect_response(lambda r: called(r.url, "NoteGuide")):
        guide.locator("[data-guide-hide]").click()
    expect(guide).to_have_count(0)
    page.reload()
    settle(page, "/flowlines", "Flow line")
    expect(page.locator("aside[aria-label=Navigation]").get_by_role("link", name="Overview")).to_be_visible()
    page.wait_for_timeout(500)
    expect(guide).to_have_count(0)
    page.locator("aside[aria-label=Navigation]").get_by_role("button", name=re.compile("^Workspace menu")).click()
    with page.expect_response(lambda r: called(r.url, "NoteGuide")):
        page.get_by_role("menu").locator("[data-menu-help=guide]").click()
    expect(guide).to_be_visible()
    expect(guide).to_contain_text("3 of 8")


def setup_github_once(page, tag: str) -> None:
    # #291 items 10 and 12: setup's GitHub step goes to GitHub and comes back to
    # itself through /github, finishes the install once, picks the repository with
    # the most open issues and brings them in with Import on and every Out switch
    # off; the tests step saves the command on Building's agent.
    step("setup: a new workspace connects GitHub from setup and comes back to its GitHub step")
    def item(n: int, title: str, state: str = "open") -> dict:
        return {"number": n, "title": title, "state": state, "body": "", "labels": [], "assignees": [],
                "html_url": f"https://github.com/stub-org/shop/issues/{n}", "updated_at": "2026-12-20T00:00:00Z",
                "closed_at": "2026-12-10T00:00:00Z" if state == "closed" else None,
                "created_at": "2026-12-01T00:00:00Z", "repository_url": "https://api.github.com/repos/stub-org/shop"}
    body = json.dumps({"installations": [INSTALLATION], "repos": {
        "stub-org/docs": [], "stub-org/shop": [item(1, "Fix the cart total"), item(2, "Add a wishlist"),
                                               item(3, "Old bug", "closed")]}}).encode()
    req = urllib.request.Request(f"{STUB}/_stub/reset", data=body, method="POST",
                                 headers={"Content-Type": "application/json"})
    with urllib.request.urlopen(req, timeout=30) as resp:
        assert resp.status == 200, f"stub reset {resp.status}"
    ctx = page.context.browser.new_context(viewport={"width": 1280, "height": 900},
                                           extra_http_headers={"X-Gate-Client": f"browser-{tag}-setup"})
    other = ctx.new_page()
    other.set_default_timeout(STEP_TIMEOUT_MS)
    errors: list[str] = []
    other.on("pageerror", lambda err: errors.append(str(err)))
    completes: list[str] = []
    other.on("request", lambda r: completes.append(r.url) if called(r.url, "CompleteGithubInstall") else None)
    try:
        other.goto(f"{BASE}/login?mode=signup")
        other.get_by_placeholder("you@company.com").fill(f"setup-{tag}@flowline-ci.invalid")
        other.get_by_placeholder("••••••••••").fill(f"Pw-{tag}-Setup7!")
        other.get_by_role("button", name="Create workspace", exact=True).click()
        settle(other, "/setup", "Name your workspace")
        other.get_by_placeholder("Acme Robotics").fill("Setup Org")
        other.get_by_placeholder("Website redesign").fill("Shop")
        other.get_by_placeholder("Website redesign").press("Enter")
        setup_at(other, "github")

        # GitHub's install page is the stub's address: it answers by sending the
        # browser to the App's one callback, /github, as GitHub does.
        def back_from_github(route) -> None:
            state = urllib.parse.parse_qs(urllib.parse.urlparse(route.request.url).query).get("state", [""])[0]
            route.fulfill(status=302, headers={"Location": f"{BASE}/github?code=stub-code&installation_id="
                                                           f"{INSTALLATION}&setup_action=install&state={state}"})
        other.route(f"{STUB}/**", back_from_github)
        other.get_by_role("button", name="Connect GitHub", exact=True).click()
        expect(other.locator("[data-setup-github=pick]")).to_be_visible()
        settle(other, r"/setup\?step=github", "Bring in your issues")
        setup_at(other, "github")
        other.wait_for_timeout(1500)
        assert len(completes) == 1, f"CompleteGithubInstall was called {len(completes)} times, expected exactly 1"

        step("setup: each repository says how much is open, the busiest is picked, and its issues come in")
        rows = other.locator("[data-setup-repo]")
        expect(other.locator("[data-setup-repo='stub-org/docs']")).to_contain_text("Nothing open")
        expect(other.locator("[data-setup-repo='stub-org/shop']")).to_contain_text("2 open issues and pull requests")
        expect(other.locator("[data-setup-repo='stub-org/shop']")).to_have_attribute("aria-checked", "true")
        assert rows.count() == 2, f"setup lists {rows.count()} repositories"
        expect(other.get_by_role("switch")).to_have_attribute("aria-checked", "true")
        other.get_by_role("button", name="Continue", exact=True).click()
        setup_at(other, "agents")
        repos = api(other, "ListRepos", {}) or []
        flags = [(r["full_name"], r["auto_sync"], r["auto_done"], r["auto_close"], r["label_sync"], r["auto_issue"])
                 for r in repos]
        assert flags == [("stub-org/shop", True, True, False, False, False)], f"setup linked {flags}"
        titles = sorted(r["title"] for r in (api(other, "ListTasks", {"scope": "all"}) or {}).get("rows", []))
        assert titles == ["Add a wishlist", "Fix the cart total", "Old bug"], f"setup brought in {titles}"

        step("setup: the tests step saves the command on Building's agent and opens the board")
        other.locator("[data-setup-act]").click()
        setup_at(other, "tests")
        expect(other.locator("[data-setup-tests=field]")).to_be_visible()
        other.locator("#setup-tests").fill("npm test")
        other.get_by_role("button", name="Open the board", exact=True).click()
        settle(other, "/board", "Board")
        builders = [a for a in api(other, "ListAgents", {}) or [] if "npm test" in a.get("commands", [])]
        assert len(builders) == 1, "the test command was not saved on one agent"
        guide = other.locator("aside[aria-label=Navigation] [data-guide]")
        expect(guide).to_contain_text("5 of 8")
        done = [name for name, ok in guide_items(other) if ok]
        assert done == ["Name the workspace", "Add your first task", "Connect GitHub", "Link a repository",
                        "Let Building run tests"], f"Getting started ticks {done}"
        assert not errors, f"setup raised {errors}"
    finally:
        ctx.close()


def run(page, tag: str) -> list[str]:
    email = f"ui-{tag}@flowline-ci.invalid"
    password = f"Pw-{tag}-Xy7!"
    title = f"UI task {tag}"

    landing_footer_once(page)
    landing_primary_once(page)
    landing_picture_once(page)
    landing_sections_once(page)
    signin_page_once(page)
    step("signed out: an app page goes to sign-in")
    page.goto(f"{BASE}/board")
    page.wait_for_url("**/login")
    expect(page.get_by_placeholder("you@company.com")).to_be_visible()

    step("sign up")
    page.goto(f"{BASE}/login?mode=signup")
    expect(page.get_by_role("heading", name="Start your first flow line.")).to_be_visible()
    page.get_by_placeholder("you@company.com").fill(email)
    page.get_by_placeholder("••••••••••").fill(password)
    page.get_by_role("button", name="Create workspace", exact=True).click()

    step("setup: workspace and first project, Enter submits and applies the flow line")
    settle(page, "/setup", "Name your workspace")
    setup_failed_once(page)
    act(page, lambda: page.get_by_placeholder("Acme Robotics").fill("CI Org"))
    expect(page.get_by_text("Your name", exact=True)).to_have_count(0)
    page.get_by_placeholder("Website redesign").fill("CI Project")
    setup_card_once(page, email)
    page.get_by_placeholder("Website redesign").press("Enter")
    setup_steps_once(page)

    step("board: opens with the create dialog on the flow line setup gave")
    settle(page, "/board", "Board")
    dialog = page.locator("[data-new-task]")
    expect(dialog).to_be_visible()
    dialog.get_by_role("button", name="Cancel", exact=True).click()
    expect(dialog).to_be_hidden()
    # A board with no task says so once, above its steps, and says where the
    # first one starts.
    expect(page.locator("[data-first-task]")).to_contain_text(f"The first one starts in {FIRST}.")
    for column in FLOW:
        expect(page.get_by_text(column, exact=True).filter(visible=True).first).to_be_visible()
    # Visible text alone could match a word elsewhere on the page, so the
    # flow line setup applied is checked exactly as well, and its four roles.
    steps = [[st["name"], st["kind"]] for st in api(page, "GetFlowLine", {"with_counts": False}) or []]
    expected = [[n, k] for n, k in zip(FLOW, FLOW_KINDS)]
    assert sorted(steps) == sorted(expected), f"setup applied {steps}, expected {expected}"
    roles = sorted(r["name"] for r in api(page, "ListRoles", {}) or [])
    assert roles == ["Architect", "Model Oversight Engineer", "Model Pilot Engineer", "Product Engineer"], (
        f"setup made the roles {roles}")

    step("board: open via the project's tabs")
    page.get_by_role("link", name="Board", exact=True).click()
    settle(page, "/board", "Board")

    step("board: create a task, Enter in its title")
    act(page, lambda: page.get_by_role("button", name="New task", exact=True).click())
    dialog = page.locator("[data-new-task]")
    expect(dialog).to_be_visible()
    title_input = dialog.locator("[data-task-title]")
    title_input.click()
    title_input.press_sequentially(title)
    expect(dialog.get_by_role("button", name="Create task", exact=True)).to_be_enabled()
    # Enter in the title creates it: React's event keeps isComposing on its
    # nativeEvent, and reading it off the event raised until #197.
    title_input.press("Enter")
    expect(dialog).to_be_hidden()

    step("board: the task row renders and survives a reload")
    card = page.get_by_role("button", name=title, exact=True)
    expect(card).to_be_visible()
    page.reload()
    expect(page.get_by_role("button", name=title, exact=True)).to_be_visible()
    expect(page.locator("[data-first-task]")).to_have_count(0)
    guide_once(page)
    page.goto(f"{BASE}/board")
    settle(page, "/board", "Board")

    # Nothing is connected and AI is off: neither column can fill, so neither
    # keeps its room, and the cells that stay sit under their heads.
    step("board: the GitHub and AI columns stay away while neither can fill")
    expect(page.locator("[data-board-heads]").get_by_text("Due", exact=True)).to_be_visible()
    shown = board_columns(page)
    assert shown == {"Due": 0}, f"the board's data columns are {shown}"

    # A wide row's spare room trails it, so Due stays beside the title; in a
    # narrow board the title gives way before any other column does. There is
    # no Role column (R3 of the polish audit): the step's header names it.
    step("board: the title column stops at its cap and the spare room trails the row")
    for width, capped in ((1440, True), (1920, True), (1100, False)):
        page.set_viewport_size({"width": width, "height": 900})
        page.wait_for_timeout(300)
        grid = row_tracks(page)
        wide, tail = grid["tracks"][1], grid["tracks"][-1]
        if capped:
            assert wide == grid["cap"] and tail > 40, f"at {width} px the row's tracks are {grid}"
        else:
            assert wide < grid["cap"] and tail == 40, f"at {width} px the row's tracks are {grid}"
        assert grid["due_after_title"] == grid["gap"], f"at {width} px Due is not beside the title: {grid}"
    page.set_viewport_size({"width": 1280, "height": 900})

    # A header is the page's own colour over a hairline and sticks while its
    # rows scroll; a step with no task is that header alone, its count 0 and
    # no chevron, still a drop target (#211: it was a 30 px sentence).
    step("board: step headers carry no fill, name their step above the rows' size, and an empty step is its header alone and takes a drop")
    shape = step_shapes(page)
    head = shape[FIRST]
    assert (head["fold"], head["filled"], head["hairline"], head["sticky"]) == ("false", False, True, True), (
        f"the {FIRST} header is {head}")
    # A step's name is a section title, so a group reads apart from its rows (#214).
    row_px = page.evaluate("() => parseFloat(getComputedStyle(document.querySelector('.board-rows [data-task-open]')).fontSize)")
    assert (head["name_px"], row_px) == (17, 13), f"the {FIRST} name is {head['name_px']} px over rows of {row_px} px"
    # Its rows sit indented under it: a row's icon under the step's, not under the chevron (#214).
    xs = page.evaluate("""(label) => {
        const group = document.querySelector(`.board-rows [data-step][aria-label="${label}"]`);
        const head = group.firstElementChild;
        const name = [...head.querySelectorAll('span')].find(s => s.textContent.trim() === label);
        const icon = [...head.querySelectorAll('svg')]
            .filter(s => s.compareDocumentPosition(name) & Node.DOCUMENT_POSITION_FOLLOWING).pop();
        const mid = el => { const r = el.getBoundingClientRect(); return Math.round(r.left + r.width / 2); };
        return {step: mid(icon), row: mid(group.querySelector('[data-task-row] svg'))};
    }""", FIRST)
    assert abs(xs["step"] - xs["row"]) <= 1, f"a {FIRST} row's icon is centred at {xs['row']} px, its step's at {xs['step']} px"
    for name in FLOW[1:]:
        empty = shape[name]
        assert (empty["fold"], empty["height"], empty["filled"], empty["hairline"], empty["sticky"]) == (
            "true", 36, False, True, True), f"the empty step {name} is {empty}"
    doing = page.locator(f"[data-step][aria-label='{WORK}']")
    expect(doing).to_contain_text(re.compile(rf"^{re.escape(WORK)}0"))
    expect(doing).not_to_contain_text("is empty")
    expect(doing.locator("[aria-expanded]")).to_have_count(0)
    expect(doing.get_by_role("button", name=f"Add a task to {WORK}")).to_have_count(1)
    drop_on(page, title, WORK)
    expect(doing.get_by_role("button", name=title, exact=True)).to_be_visible()
    # The step's header names the role that owns it, and no row repeats it
    # (#194; the Role column went in R3 of the polish audit).
    expect(doing.locator("[data-step-owner]")).to_have_text("Model Pilot Engineer")
    expect(doing.locator("[data-task-row] [data-col]")).to_have_count(3)
    expect(page.locator("[data-board-heads] [data-head]")).to_have_text(["Task", "Due", "GitHub", "AI"])
    shape = step_shapes(page)
    assert (shape[FIRST]["fold"], shape[WORK]["fold"]) == ("true", "false"), f"after the drop the steps are {shape}"
    drop_on(page, title, FIRST)
    expect(page.locator(f"[data-step][aria-label='{FIRST}']").get_by_role("button", name=title, exact=True)).to_be_visible()
    expect(page.locator(f"[data-step][aria-label='{FIRST}'] [data-step-owner]")).to_have_text("Anyone")
    expect(doing).to_have_attribute("data-fold", "true")
    move_motion_once(page, title)

    # The step line stays on screen while the board scrolls, marks the step
    # in view and scrolls to a step on a click. A short window makes this
    # board, one task long, scroll. The drops above are still being answered:
    # each reply swaps its row in, so the counts are read once the last one
    # has said so. In this window the first step lands on the page's last pixel, and
    # the page's end still marks the last step.
    step("board: the step line stays pinned, marks the step in view and jumps to a step on a click")
    expect(page.get_by_text(f"Moved to {FIRST}", exact=True).first).to_be_visible()
    page.set_viewport_size({"width": 1280, "height": 300})
    page.evaluate("() => scrollTo(0, 0)")
    marked = page.locator("[data-step-line] [aria-current=location]")
    expect(marked).to_contain_text(FIRST)
    line = step_line(page)
    assert line["loads"] == {name: 100 if name == FIRST else 0 for name in FLOW}, f"the step line's loads are {line}"
    seam = page.evaluate("""() => {
        const heads = document.querySelector('[data-board-heads]');
        const under = parseFloat(getComputedStyle(heads).top) + heads.getBoundingClientRect().height;
        return {under, head: parseFloat(getComputedStyle(document.querySelector('.step-head')).top)};
    }""")
    assert seam["head"] == seam["under"], f"a step's header pins {seam['head']} px down, and the column heads end at {seam['under']}"
    page.locator("[data-step-line]").get_by_role("button", name=re.compile("^Done")).click()
    expect(marked).to_contain_text("Done")
    page.wait_for_function("() => scrollY > 60 && document.querySelector('[data-step-line]').getBoundingClientRect().top < 10")
    page.wait_for_timeout(400)
    line = step_line(page)
    assert 0 <= line["top"] < 10 and line["marked"] == "Done", f"after a jump to Done the step line is {line}"
    page.mouse.move(700, 200)
    page.mouse.wheel(0, -2000)
    expect(marked).to_contain_text(FIRST)
    page.mouse.wheel(0, 2000)
    expect(marked).to_contain_text("Done")
    page.set_viewport_size({"width": 1280, "height": 900})

    # A row is quiet at rest: its move arrow waits for the pointer or for
    # keyboard focus and stays while its menu is open, its checklist is a ring
    # beside the count.
    step("board: a row's arrow waits for hover or focus, and its checklist is a ring")
    row = page.locator("[data-task-row]").filter(has_text=title).first
    task_id = row.get_attribute("data-task-row")
    made = api(page, "AddChecklistItem", {"task_id": task_id, "text": "Write the test"})
    api(page, "AddChecklistItem", {"task_id": task_id, "text": "Make it pass"})
    api(page, "SetChecklistItem", {"task_id": task_id, "item_id": made["checklist"][0]["id"], "done": "yes"})
    page.reload()
    ring = row.locator("[data-checklist]").filter(visible=True)
    expect(ring).to_have_attribute("data-checklist", "1/2")
    expect(ring).to_have_attribute("aria-label", "Checklist: 1 of 2 done")
    expect(ring.locator("svg")).to_have_count(1)
    arrow = row.locator(".row-move")
    page.mouse.move(640, 8)
    expect(arrow).to_have_css("opacity", "0")
    row.hover()
    expect(arrow).to_have_css("opacity", "1")
    page.mouse.move(640, 8)
    expect(arrow).to_have_css("opacity", "0")
    page.locator("[data-board-search]").first.click()
    page.mouse.move(640, 8)
    opener = row.get_by_role("button", name=title, exact=True)
    for _ in range(30):
        if page.evaluate("() => document.activeElement.hasAttribute('data-task-open')"):
            break
        page.keyboard.press("Tab")
    expect(opener).to_be_focused()
    expect(arrow).to_have_css("opacity", "1")
    page.keyboard.press("m")
    expect(page.get_by_role("menu")).to_be_visible()
    expect(arrow).to_have_css("opacity", "1")
    page.keyboard.press("Escape")
    expect(page.get_by_role("menu")).to_be_hidden()
    # The row takes focus back on a timer, after the menu is gone.
    expect(opener).to_be_focused()
    page.evaluate("() => document.activeElement.blur()")
    expect(arrow).to_have_css("opacity", "0")

    # A row was once one button with the arrow's button inside it, so it was
    # announced as every cell run together. It is a list item with two controls,
    # each named for its own job; the rest of the row opens the task by mouse.
    # Safari's Tab skips a button with no tabindex of its own, hence that check.
    step("board: a row is a list item with two controls side by side, each with its own name")
    nested = page.evaluate("""() => [...document.querySelectorAll('.board-rows :is(button, a, [role=button])')]
        .filter(el => el.parentElement.closest('button, a, [role=button]'))
        .map(el => el.getAttribute('aria-label') || el.innerText)""")
    assert nested == [], f"controls inside another control on the board: {nested}"
    items = page.get_by_role("list").get_by_role("listitem")
    expect(items.filter(has=page.get_by_role("button", name=title, exact=True))).to_have_count(1)
    expect(row.get_by_role("button")).to_have_count(2)
    expect(arrow).to_have_accessible_name(f"Move {title}")
    for control in (opener, arrow):
        expect(control).to_have_attribute("tabindex", "0")
    pane = page.locator("[data-task-sheet]")
    opener.focus()
    page.keyboard.press("Tab")
    expect(arrow).to_be_focused()
    page.keyboard.press("Enter")
    expect(page.get_by_role("menu")).to_be_visible()
    expect(pane).to_have_count(0)
    page.keyboard.press("Escape")
    expect(page.get_by_role("menu")).to_be_hidden()
    expect(arrow).to_be_focused()
    page.keyboard.press("Shift+Tab")
    expect(opener).to_be_focused()
    page.keyboard.press("Enter")
    expect(pane.get_by_label("Title", exact=True)).to_have_value(title)
    page.keyboard.press("Escape")
    expect(pane).to_have_count(0)
    expect(opener).to_be_focused()
    place = row.bounding_box()
    page.mouse.click(place["x"] + place["width"] - 70, place["y"] + place["height"] / 2)
    expect(pane.get_by_label("Title", exact=True)).to_have_value(title)
    page.keyboard.press("Escape")
    expect(pane).to_have_count(0)
    expect(opener).to_be_focused()

    phone_board_once(page, title)
    phone_row_shape_once(page, title)

    # Docked, the sheet covers nothing of the board and the board keeps its
    # room; in a window too small to dock it covers the board whole, scrimmed.
    step("board: the task sheet docks beside the list and hides no column")
    page.get_by_role("button", name=title, exact=True).first.click()
    pane = page.locator("[data-task-sheet]")
    expect(pane.get_by_label("Title", exact=True)).to_have_value(title)
    page.wait_for_timeout(400)
    placed = sheet_place(page)
    assert placed == {"beside": "true", "scrim": False, "pane": "docked", "full_height": True, "under": 0}, (
        f"at 1280 px the task sheet is {placed}")
    page.set_viewport_size({"width": 1100, "height": 900})
    expect(page.locator("[data-slot=sheet-overlay]")).to_be_visible()
    page.wait_for_timeout(400)
    placed = sheet_place(page)
    assert (placed["beside"], placed["scrim"], placed["pane"], placed["full_height"]) == ("false", True, "off", True), (
        f"at 1100 px the task sheet is {placed}")
    page.set_viewport_size({"width": 1280, "height": 900})
    expect(page.locator("[data-slot=sheet-overlay]")).to_have_count(0)
    expect(pane.get_by_label("Title", exact=True)).to_have_value(title)
    pane.get_by_role("button", name="Close", exact=True).click()
    expect(pane).to_be_hidden()
    expect(page.locator("[data-pane=off]")).to_have_count(1)

    step("board: the row opens the sheet, and Save shows only after an edit")
    page.get_by_role("button", name=title, exact=True).first.click()
    dialog = page.locator("[data-task-sheet]")
    expect(dialog.get_by_label("Title", exact=True)).to_have_value(title)
    expect(dialog.get_by_role("button", name="Save", exact=True)).to_have_count(0)
    dialog.get_by_label("Title", exact=True).press_sequentially(" edited")
    expect(dialog.get_by_role("button", name="Save", exact=True)).to_be_visible()

    step("board: Esc or Close with an edit asks before dropping it")
    page.keyboard.press("Escape")
    expect(dialog).to_be_visible()
    expect(dialog.get_by_text("Save or discard them before closing.")).to_be_visible()
    dialog.get_by_role("button", name="Keep editing", exact=True).click()
    expect(dialog.get_by_text("Save or discard them before closing.")).to_have_count(0)
    dialog.get_by_role("button", name="Close", exact=True).click()
    expect(dialog.get_by_text("Save or discard them before closing.")).to_be_visible()
    dialog.get_by_role("button", name="Discard", exact=True).click()
    expect(dialog).to_be_hidden()
    page.get_by_role("button", name=title, exact=True).first.click()
    expect(dialog.get_by_label("Title", exact=True)).to_have_value(title)
    dialog.get_by_label("Title", exact=True).press_sequentially(" edited")
    dialog.get_by_label("Title", exact=True).fill(title)
    expect(dialog.get_by_role("button", name="Save", exact=True)).to_have_count(0)

    step("board: the PR field refuses text that is not a pull request link")
    dialog.get_by_role("button", name="Pull request", exact=True).click()
    dialog.get_by_label("Pull request link", exact=True).fill("not a url")
    expect(dialog.get_by_role("alert").filter(has_text="Not a pull request link")).to_be_visible()
    expect(dialog.get_by_role("button", name="Save", exact=True)).to_be_disabled()
    dialog.get_by_label("Pull request link", exact=True).fill("https://github.com/org/repo/pull/12")
    expect(dialog.get_by_role("alert").filter(has_text="Not a pull request link")).to_have_count(0)
    expect(dialog.get_by_role("button", name="Save", exact=True)).to_be_enabled()
    dialog.get_by_label("Pull request link", exact=True).fill("")
    dialog.get_by_role("button", name="Close", exact=True).click()
    expect(dialog).to_be_hidden()

    step("board: a move into a handoff step from the sheet asks for the hand-off")
    pr = "https://github.com/org/repo/pull/3"
    page.get_by_role("button", name=title, exact=True).first.click()
    expect(dialog.get_by_label("Title", exact=True)).to_have_value(title)
    dialog.get_by_role("button", name="Move", exact=False).first.click()
    page.get_by_role("menuitem").filter(has_text=HANDOFF).first.click()
    handoff = page.get_by_role("dialog", name="Review handoff")
    expect(handoff).to_be_visible()
    handoff.get_by_placeholder("https://github.com/...").fill(pr)
    handoff.get_by_role("button", name="Save", exact=True).click()
    expect(handoff).to_be_hidden()
    expect(dialog.get_by_label("Pull request link", exact=True)).to_have_value(pr)
    expect(dialog.get_by_role("button", name="Save", exact=True)).to_have_count(0)
    dialog.get_by_role("button", name="Move", exact=False).first.click()
    page.get_by_role("menuitem").filter(has_text=FIRST).first.click()
    expect(handoff).to_be_hidden()
    dialog.get_by_role("button", name="Close", exact=True).click()
    expect(dialog).to_be_hidden()

    step("board: a row move into a handoff step opens with the task's PR link")
    page.get_by_role("button", name=f"Move {title}", exact=True).click()
    page.get_by_role("menuitem").filter(has_text=HANDOFF).first.click()
    expect(handoff).to_be_visible()
    expect(handoff.get_by_placeholder("https://github.com/...")).to_have_value(pr)
    handoff.get_by_role("button", name="Skip", exact=True).click()
    expect(handoff).to_be_hidden()
    page.get_by_role("button", name=f"Move {title}", exact=True).click()
    page.get_by_role("menuitem").filter(has_text=FIRST).first.click()

    delete_task_once(page, tag, title)
    new_task_still_once(page)
    sidebar_count_once(page, title)
    sheet_move_key_once(page, title)
    keyboard_sheet_once(page, title)
    board_header_once(page)
    sheet_document_once(page, title)
    title_flight_once(page, title)
    phone_swipe_once(page, title)

    step("flow line, roadmap and overview pages render")
    page.get_by_role("link", name="Flow line", exact=True).click()
    settle(page, "/flowlines", "Flow line")
    page.get_by_role("link", name="Roadmap", exact=True).click()
    roadmap_open(page)
    page.get_by_role("link", name="Overview", exact=True).click()
    expect(page.get_by_role("heading", name="Overview", exact=True)).to_be_visible()

    read_cache_once(page)
    card_surfaces_once(page)
    page_scroll_once(page)
    type_scale_once(page)
    control_heights_once(page)
    workspace_sections_once(page)
    scroll_strips_once(page)
    ai_agents_once(page)
    ai_bar_once(page)
    start_agents_once(page)
    skill_file_once(page)
    allowed_commands_once(page)
    agent_menus_once(page)
    choose_agent_once(page)
    agent_settings_once(page)
    main_repo_once(page)
    on_its_own_once(page)
    agents_elsewhere_once(page)
    chat_once(page)
    mcp_token_once(page)
    dashed_edges_once(page)
    github_install_once(page)
    sheet_server_once(page)
    repo_cards_once(page)
    auto_issue_once(page)
    project_tab_once(page)
    sheet_review_by_once(page)
    undo_place_once(page)
    filter_sets_once(page)
    filter_panel_once(page)
    ai_run_once(page)
    flow_roles_once(page)
    flow_fit_once(page)
    flow_view_only_once(page)
    role_names_once(page)
    roadmap_fit_once(page)
    roadmap_agenda_once(page)
    overview_worklist_once(page)
    overview_figures_once(page)
    load_failure_once(page)
    phone_title_once(page)
    touch_targets_once(page)
    second_project_once(page)
    new_project_once(page)
    activity_sidebar_once(page)
    setup_github_once(page, tag)
    sign_out_once(page, email, password)
    return []


# The colour a token resolves to, as getComputedStyle reports a colour.
TOKEN_COLOUR = """name => { const s = document.createElement('span'); s.style.color = `var(${name})`;
    document.body.append(s); const c = getComputedStyle(s).color; s.remove(); return c; }"""

HEAD_ROW = """() => {
    const box = el => el && el.checkVisibility() ? el.getBoundingClientRect() : null;
    const head = document.querySelector('.project-head');
    const named = name => name === 'Search'
        ? head.querySelector('[data-board-search]').closest('label')
        : [...head.querySelectorAll('button, a')].find(e => e.checkVisibility() && e.innerText.trim().startsWith(name));
    const at = {};
    for (const name of ['Board', 'Filter', 'Display', 'Search', 'New task', 'Chat']) {
        const b = box(named(name));
        at[name] = b ? {top: Math.round(b.top), left: Math.round(b.left), right: Math.round(b.right)} : null;
    }
    const title = [...document.querySelectorAll('.board-rows [data-task-open]')].find(e => e.checkVisibility());
    return {at, title: title ? Math.round(title.getBoundingClientRect().top) : null,
            wide: document.documentElement.scrollWidth};
}"""


def board_header_once(page) -> None:
    # #291 item 6: Filter, saved sets, Display and search take a row of their own
    # under the name, the views, New task and Chat at every width, so they never
    # move when the room changes (R12 had them share the row from 1120 px of
    # header). The views are a segmented control, and the column heads draw their
    # grips only while the pointer is over them.
    step("board: the tools have a row of their own under the views at 1440 and 1280 px, with nothing overlapping")
    page.set_viewport_size({"width": 1440, "height": 900})
    page.goto(f"{BASE}/board")
    settle(page, "/board", "Board")
    page.mouse.move(5, 895)
    for wide in (1440, 1280):
        if wide != 1440:
            page.set_viewport_size({"width": wide, "height": 900})
            page.wait_for_timeout(300)
        row = page.evaluate(HEAD_ROW)
        at = row["at"]
        assert all(at.values()), f"the header at {wide} px is missing an item: {row}"
        top = [at[n]["top"] for n in ("Board", "New task", "Chat")]
        tools = [at[n]["top"] for n in ("Filter", "Display", "Search")]
        assert max(top) - min(top) <= 4 and max(tools) - min(tools) <= 4, f"the header's rows at {wide} px: {row}"
        assert min(tools) > max(top) + 20, f"the tools share the views' row at {wide} px: {row}"
        assert at["Search"]["right"] <= wide and at["Display"]["right"] < at["Search"]["left"], f"the tools at {wide} px: {row}"
        assert row["wide"] == wide, f"the header at {wide} px is {row['wide']} px wide"
        if wide == 1440:
            held = tools
            assert row["title"] is not None and row["title"] <= 215, f"the first task starts at {row['title']} px"
        else:
            assert tools == held, f"the tools moved between 1440 and {wide} px: {held} then {tools}"
    page.set_viewport_size({"width": 1440, "height": 900})
    page.wait_for_timeout(300)
    expect(page.locator("[data-board-count]")).to_have_count(0)
    track = page.locator("nav[aria-label='Project views']")
    assert track.evaluate("e => getComputedStyle(e).backgroundColor") != "rgba(0, 0, 0, 0)", "the views are not a segmented track"
    grip = page.locator("[data-board-heads] [role=separator] > span").first
    assert grip.evaluate("e => getComputedStyle(e).backgroundColor") == "rgba(0, 0, 0, 0)", "a column grip shows at rest"
    page.locator("[data-board-heads]").hover()
    expect(grip).not_to_have_css("background-color", "rgba(0, 0, 0, 0)")

    # R1 and R2: the primary button is ink, and a focused field draws a halo
    # outside it and keeps its border. R16: a dialog arrives on --motion-sheet.
    step("board: New task is ink, a focused field draws a halo, and a dialog arrives on the sheet's motion")
    ink = page.evaluate(TOKEN_COLOUR, "--action")
    new_task = page.get_by_role("button", name=re.compile("^New task")).filter(visible=True).first
    expect(new_task).to_have_css("background-color", ink)
    search = page.locator("[data-head-tools] label.field-halo").first
    border = search.evaluate("e => getComputedStyle(e).borderTopColor")
    search.locator("input").focus()
    expect(search).to_have_css("box-shadow", re.compile(r"0px 0px 0px 3px"))
    expect(search).to_have_css("border-top-color", border)
    expect(search).to_have_css("outline-style", "none")
    page.keyboard.press("Escape")
    new_task.click()
    dialog = page.locator("[data-new-task]")
    expect(dialog).to_be_visible()
    took = dialog.evaluate("e => getComputedStyle(e.closest('[data-slot=dialog-content]') || e).animationDuration")
    assert took == "0.2s", f"the new task dialog arrives in {took}, not --motion-sheet"
    page.keyboard.press("Escape")
    expect(dialog).to_be_hidden()


def phone_swipe_once(page, title: str) -> None:
    # R21 of the polish audit: below lg a row is swiped for Move and Done and
    # held for the step menu, so the arrow is not drawn. Touch is dispatched
    # through Chromium's own input, so the step runs in Chromium only.
    if page.context.browser.browser_type.name != "chromium":
        return
    step("phone: a swiped row shows Move and Done, Done moves it, a long press opens the step menu, a tap opens it")
    page.set_viewport_size({"width": 390, "height": 844})
    page.goto(f"{BASE}/board")
    settle(page, "/board", "Board")
    cdp = page.context.new_cdp_session(page)
    cdp.send("Emulation.setTouchEmulationEnabled", {"enabled": True, "maxTouchPoints": 1})

    def touch(kind: str, x: float = 0, y: float = 0) -> None:
        points = [] if kind == "touchEnd" else [{"x": x, "y": y}]
        cdp.send("Input.dispatchTouchEvent", {"type": kind, "touchPoints": points})

    try:
        row = page.locator("[data-task-row]").filter(has_text=title).first
        expect(row.locator("[data-row-move-slot]")).to_have_css("width", "1px")
        box = row.bounding_box()
        mid = box["y"] + box["height"] / 2
        touch("touchStart", 330, mid)
        for x in range(330, 130, -20):
            touch("touchMove", x, mid)
            page.wait_for_timeout(16)
        touch("touchEnd")
        acts = row.locator("[data-swipe-acts]")
        expect(acts.get_by_role("button")).to_have_text(["Move", "Done"])
        expect(page.locator("[data-task-sheet]")).to_have_count(0)
        acts.get_by_role("button", name="Done", exact=True).click()
        toast = page.locator("[data-sonner-toast]").filter(has_text="Moved to Done")
        expect(toast).to_be_visible()
        toast.get_by_role("button", name="Undo").click()
        row = page.locator(f"[data-step][aria-label='{FIRST}'] [data-task-row]").filter(has_text=title).first
        expect(row).to_be_visible()
        box = row.bounding_box()
        mid = box["y"] + box["height"] / 2
        touch("touchStart", 200, mid)
        page.wait_for_timeout(700)
        touch("touchEnd")
        expect(page.get_by_role("menu")).to_be_visible()
        expect(page.locator("[data-task-sheet]")).to_have_count(0)
        page.keyboard.press("Escape")
        expect(page.get_by_role("menu")).to_have_count(0)
    finally:
        cdp.send("Emulation.setTouchEmulationEnabled", {"enabled": False})
        cdp.detach()
        page.set_viewport_size({"width": 1280, "height": 900})


def phone_title_once(page) -> None:
    # R6 of the polish audit: a phone shows a page's name once. The page's h1
    # is the large title, and the bar's name shows only once it has scrolled
    # under the bar.
    step("phone: the Overview's h1 is the large title, and the bar's name shows once it scrolls away")
    page.set_viewport_size({"width": 390, "height": 600})
    page.goto(f"{BASE}/overview")
    heading = page.get_by_role("heading", name="Overview", level=1)
    expect(heading).to_be_visible()
    expect(heading).to_have_css("font-size", "34px")
    bar = page.locator("[data-phone-title]")
    expect(bar).to_have_attribute("data-folded", "false")
    expect(bar).to_have_css("opacity", "0")
    page.evaluate("() => window.scrollTo(0, 400)")
    expect(bar).to_have_attribute("data-folded", "true")
    expect(bar).to_have_css("opacity", "1")
    page.evaluate("() => window.scrollTo(0, 0)")
    page.set_viewport_size({"width": 1280, "height": 900})


def signin_page_once(page) -> None:
    # R8 of the polish audit: since #192 Flowline sets the line, so the sign-in
    # page says what a workspace is given; its picture has no dashed edge, and
    # the privacy note sits under the button, in the form's card.
    step("signed out: the sign-in page says Flowline's seven steps, draws nothing dashed, and keeps the note in its card")
    page.set_viewport_size({"width": 1440, "height": 900})
    page.goto(f"{BASE}/login")
    expect(page.get_by_text("Seven steps from issue to Done.")).to_be_visible()
    expect(page.get_by_text("Draw how your team works")).to_have_count(0)
    expect(page.locator("[data-auth-line] > *")).to_have_count(7)
    found = page.evaluate(DASHED, "body")
    assert found == [], f"the sign-in page's dashed edges are {found}"
    card = page.locator("[data-auth-card]")
    expect(card.locator("[data-auth-private]")).to_have_text("Your workspace is private to your account.")
    note, button = card.locator("[data-auth-private]").bounding_box(), card.get_by_role("button", name="Sign in", exact=True).bounding_box()
    assert note["y"] > button["y"] + button["height"], f"the note {note} is not under the button {button}"
    page.goto(f"{BASE}/login?mode=signup")
    expect(page.get_by_text("add your people")).to_have_count(0)
    page.set_viewport_size({"width": 1280, "height": 900})


def landing_footer_once(page) -> None:
    # The footer once shipped three bracketed stand-ins as plain text. Every
    # item is a link with an address, a link into the page has its target, and
    # the page holds no bracketed words.
    step("signed out: the landing page's footer holds links only, no stand-in text")
    page.goto(f"{BASE}/")
    nav = page.get_by_role("navigation", name="Footer")
    expect(nav).to_be_visible()
    expect(nav.locator(":scope > :not(a[href]), :scope > a[href='']")).to_have_count(0)
    expect(nav.get_by_role("link", name="Contact", exact=True)).to_have_attribute(
        "href", re.compile(r"^https://github\.com/[^/]+/[^/]+/issues$"))
    for href in nav.locator(":scope > a[href^='#']").evaluate_all("els => els.map(e => e.getAttribute('href'))"):
        expect(page.locator(href)).to_have_count(1)
    stand_ins = re.findall(r"\[[A-Za-z][^\]\n]*\]", page.locator("body").inner_text())
    assert not stand_ins, f"the landing page shows stand-in text: {stand_ins}"


# The links and buttons in view that are filled with the primary colour.
FILLED_IN_VIEW = """() => {
    const probe = document.body.appendChild(document.createElement('i'));
    probe.style.background = 'var(--primary)';
    const primary = getComputedStyle(probe).backgroundColor;
    probe.remove();
    return [...document.querySelectorAll('a, button')].filter((el) => {
        const box = el.getBoundingClientRect();
        return el.checkVisibility() && box.bottom > 0 && box.top < innerHeight
            && getComputedStyle(el).backgroundColor === primary;
    }).map((el) => ({name: el.innerText.trim(), header: !!el.closest('header')}));
}"""


def landing_primary_once(page) -> None:
    # Issue #92: a phone's first screen held two filled buttons with the same
    # words, the header's and the hero's. The header's is a plain link there.
    step("signed out: a phone's landing page has one filled button on its first screen, the hero's")
    page.set_viewport_size({"width": 390, "height": 844})
    page.goto(f"{BASE}/")
    expect(page.get_by_role("heading", level=1)).to_be_visible()
    plain = page.locator("header").get_by_role("link", name="Create workspace", exact=True)
    expect(plain).to_be_visible()
    filled = page.evaluate(FILLED_IN_VIEW)
    assert [f["header"] for f in filled] == [False], f"the first screen's filled buttons: {filled}"
    page.set_viewport_size({"width": 1280, "height": 900})


# The product picture in view: how many runs of text it draws and the smallest,
# in the pixels it is drawn at (a `zoom` on the way up scales the font size).
PICTURE_TEXT = """() => {
    const picture = [...document.querySelectorAll('[role=img].lp-shot')].find((el) => el.checkVisibility());
    const sizes = [];
    const walk = document.createTreeWalker(picture, NodeFilter.SHOW_TEXT);
    while (walk.nextNode()) {
        const el = walk.currentNode.parentElement;
        if (!walk.currentNode.textContent.trim() || !el.checkVisibility()) continue;
        let zoom = 1;
        for (let up = el; up; up = up.parentElement) zoom *= parseFloat(getComputedStyle(up).zoom) || 1;
        sizes.push(Math.round(parseFloat(getComputedStyle(el).fontSize) * zoom * 10) / 10);
    }
    return {texts: sizes.length, smallest: Math.min(...sizes), page: document.documentElement.scrollWidth};
}"""


def landing_picture_once(page) -> None:
    # Issue #85: on a phone the picture was the desktop board at 62%, so its
    # 13.5 px text drew at about 8 px. Below md the page draws a phone's board.
    step("signed out: a phone's product picture is a phone's board, with no text under 12 px")
    page.set_viewport_size({"width": 390, "height": 844})
    page.goto(f"{BASE}/")
    picture = page.get_by_role("img", name=re.compile("^The Flowline board"))
    expect(picture).to_have_count(1)
    drawn = page.evaluate(PICTURE_TEXT)
    assert drawn["texts"] > 10 and drawn["smallest"] >= 12 and drawn["page"] <= 390, \
        f"the phone's picture draws small or wide: {drawn}"
    expect(picture).to_have_attribute("aria-label", re.compile("on a phone"))
    page.set_viewport_size({"width": 1280, "height": 900})
    expect(picture).to_have_count(1)
    expect(picture).to_have_attribute("aria-label", re.compile("five of the line's steps"))


def landing_sections_once(page) -> None:
    # #199: the page sells only what ships. Its sections are the three the
    # header names, the line is Flowline's, and the only dashed edge is the
    # AI chip of the row an agent is coding.
    step("signed out: the landing page is Product, How it works and FAQ, each a link that lands")
    page.goto(f"{BASE}/")
    nav = page.get_by_role("navigation", name="Page sections")
    expect(nav.get_by_role("link").first).to_be_visible()
    names = [n.strip() for n in nav.get_by_role("link").all_inner_texts()]
    assert names == ["Product", "How it works", "FAQ", "Docs"], f"the header's sections are {names}"
    for href in nav.locator("a[href^='#']").evaluate_all("els => els.map(e => e.getAttribute('href'))"):
        expect(page.locator(href)).to_have_count(1)
    expect(page.locator("#product h3")).to_have_count(3)
    expect(page.locator("#how li")).to_have_count(3)
    step("signed out: the questions say the line is Flowline's, and only an agent's chip is dashed")
    question = page.locator("#faq details").filter(has_text="Can I change the steps?")
    question.locator("summary").click()
    expect(question).to_contain_text("Flowline sets the line")
    found = page.evaluate(DASHED, "main")
    assert found == ["Coding"], f"the landing page's dashed edges are {found}"


def delete_task_once(page, tag: str, kept: str) -> None:
    # A delete cannot be taken back, so the sheet asks first. A second task is
    # made for it: the steps after this one still use the first.
    step("board: Delete task asks first, and Cancel keeps the task")
    doomed = f"Throwaway {tag}"
    page.get_by_role("button", name="New task", exact=True).click()
    creator = page.locator("[data-new-task]")
    creator.locator("[data-task-title]").click()
    creator.locator("[data-task-title]").press_sequentially(doomed)
    creator.get_by_role("button", name="Create task", exact=True).click()
    expect(creator).to_be_hidden()
    page.get_by_role("button", name=doomed).first.click()
    sheet = page.locator("[data-task-sheet]")
    expect(sheet.get_by_label("Title", exact=True)).to_have_value(doomed)
    deletes: list[str] = []

    def record(req) -> None:
        if called(req.url, "DeleteTask"):
            deletes.append(req.url)

    page.on("request", record)
    question = page.get_by_role("dialog", name=f"Delete “{doomed}”?")
    sheet.get_by_role("button", name="More actions", exact=True).click()
    page.get_by_role("menuitem", name="Delete task", exact=True).click()
    expect(question).to_be_visible()
    expect(question.get_by_text("it cannot be brought back")).to_be_visible()
    question.get_by_role("button", name="Cancel", exact=True).click()
    expect(question).to_be_hidden()
    expect(sheet.get_by_label("Title", exact=True)).to_have_value(doomed)
    expect(sheet.get_by_role("button", name="More actions", exact=True)).to_be_focused()
    assert not deletes, "Delete task wrote before it was confirmed"

    step("board: confirming the delete removes the task and no other")
    sheet.get_by_role("button", name="More actions", exact=True).click()
    page.get_by_role("menuitem", name="Delete task", exact=True).click()
    question.get_by_role("button", name="Delete task", exact=True).click()
    expect(sheet).to_be_hidden()
    expect(page.get_by_role("button", name=doomed)).to_have_count(0)
    expect(page.get_by_role("button", name=kept).first).to_be_visible()
    page.remove_listener("request", record)
    assert len(deletes) == 1, f"one delete was confirmed, DeleteTask ran {len(deletes)} times"


def sidebar_count_once(page, title: str) -> None:
    # The sidebar's open count comes from the cached workspace, which a move
    # does not read again by itself: the count must follow with no reload.
    # The board prints no count of its own (R12 of the polish audit): the
    # sidebar's is the one the page shows.
    step("board: a move to Done drops the sidebar's open count at once, and a move back restores it")
    count = page.locator("aside[aria-label=Navigation] button", has_text="CI Project").locator("[data-open-count]")
    expect(count).to_have_text("1 open")
    expect(page.locator("[data-board-count]")).to_have_count(0)
    page.get_by_role("button", name=title, exact=True).first.click()
    sheet = page.locator("[data-task-sheet]")
    expect(sheet.get_by_label("Title", exact=True)).to_have_value(title)
    sheet.get_by_role("button", name="Move", exact=False).first.click()
    page.get_by_role("menuitem").filter(has_text="Done").first.click()
    expect(count).to_have_text("0 open")
    sheet.get_by_role("button", name="Move", exact=False).first.click()
    page.get_by_role("menuitem").filter(has_text=FIRST).first.click()
    expect(count).to_have_text("1 open")
    sheet.get_by_role("button", name="Close", exact=True).click()
    expect(sheet).to_be_hidden()


def sheet_move_key_once(page, title: str) -> None:
    # Issue #9: a move or Escape puts focus back on the sheet's Move, whose
    # trigger kept every key from the sheet, so M did nothing until a click.
    step("board: M in the sheet opens Move again right after a move, and after Escape")
    page.get_by_role("button", name=title, exact=True).first.click()
    sheet = page.locator("[data-task-sheet]")
    expect(sheet.get_by_label("Title", exact=True)).to_have_value(title)
    move = sheet.get_by_role("button", name="Move", exact=False).first
    menu = page.get_by_role("menu")
    page.keyboard.press("m")
    expect(menu).to_be_visible()
    with page.expect_response("**/MoveTask") as moved:
        page.keyboard.press(str(FLOW.index(WORK) + 1))
    assert moved.value.ok, f"the move to {WORK} answered {moved.value.status}"
    expect(menu).to_be_hidden()
    expect(move).to_be_focused()
    page.keyboard.press("m")
    expect(menu).to_be_visible()
    page.keyboard.press("Escape")
    expect(menu).to_be_hidden()
    expect(move).to_be_focused()
    page.keyboard.press("m")
    expect(menu).to_be_visible()
    with page.expect_response("**/MoveTask"):
        page.keyboard.press(str(FLOW.index(FIRST) + 1))
    expect(menu).to_be_hidden()
    sheet.get_by_role("button", name="Close", exact=True).click()
    expect(sheet).to_be_hidden()


def keyboard_sheet_once(page, title: str) -> None:
    # Issue #95: the board's keys worked and nothing listed them, J and K least
    # of all. ? lists every key under the name this machine gives it, the name
    # the hints use too (#34), and it waits while a field has focus.
    step("keys: ? lists every key by this machine's names, waits in a field, and the palette and the hints agree")
    mac = page.evaluate("() => /Mac|iP/.test(navigator.platform || navigator.userAgent || '')")
    mod = "⌘" if mac else "Ctrl "
    side = page.locator("aside[aria-label=Navigation]")
    keys = page.locator("[data-keyboard-sheet]")
    row_title = page.get_by_role("button", name=title, exact=True).first
    row_title.focus()
    page.keyboard.press("?")
    expect(keys.get_by_role("heading", name="Keyboard", exact=True)).to_be_visible()
    for combo, what in (("J", "Next task, with one open"), ("K", "Previous task, with one open"),
                        ("Enter", "Open the task in focus"), ("/", "Search tasks"), ("mod+K", "Search or jump")):
        expect(keys.locator(f"[data-key-row='{combo}'] dd").first).to_have_text(what)
    expect(keys.locator("[data-key-row='mod+K'] kbd")).to_have_text(f"{mod}K")
    expect(keys.locator("[data-key-row='mod+,'] dd").first).to_have_text("Open Settings")
    expect(keys.locator("[data-key-row='mod+,'] kbd")).to_have_text(f"{mod},")
    expect(side.locator("[data-settings-open]")).to_have_attribute("title", f"Settings ({mod},)")
    expect(side.locator(".kbd").first).to_have_text(f"{mod}K")
    expect(side.locator("button", has_text="Search").first).to_have_attribute("title", f"Search or jump ({mod}K)")
    expect(page.locator("main button", has_text="New task").first).to_have_attribute("title", "New task (N)")
    expect(page.locator("[data-task-row] .row-move").first).to_have_attribute("title", "Move to another step (M)")
    page.keyboard.press("Escape")
    expect(keys).to_be_hidden()
    expect(row_title).to_be_focused()

    page.keyboard.press("n")
    draft = page.locator("[data-new-task]")
    field = draft.get_by_label("Title", exact=True)
    expect(field).to_be_focused()
    page.keyboard.type("Why?")
    expect(field).to_have_value("Why?")
    expect(keys).to_be_hidden()
    field.fill("")
    draft.get_by_role("button", name="Cancel", exact=True).click()
    expect(draft).to_be_hidden()

    page.keyboard.press("ControlOrMeta+k")
    box = page.get_by_label("Search pages, actions and tasks", exact=True)
    expect(box).to_be_focused()
    page.keyboard.type("?")
    expect(box).to_have_value("?")
    expect(keys).to_be_hidden()
    box.fill("keyboard")
    expect(page.get_by_role("option").filter(has_text="Keyboard shortcuts")).to_have_attribute("aria-selected", "true")
    page.keyboard.press("Enter")
    expect(keys.get_by_role("heading", name="Keyboard", exact=True)).to_be_visible()
    expect(box).to_be_hidden()
    page.keyboard.press("Escape")
    expect(keys).to_be_hidden()
    expect(row_title).to_be_focused()

    # The other kind of keyboard, whichever this machine is not.
    theirs = "Ctrl " if mac else "⌘"
    other = page.context.new_page()
    other.set_default_timeout(STEP_TIMEOUT_MS)
    other.add_init_script("Object.defineProperty(navigator, 'platform', {get: () => '%s'});" % ("Linux x86_64" if mac else "MacIntel"))
    other.goto(f"{BASE}/board")
    expect(other.locator("aside[aria-label=Navigation] .kbd").first).to_have_text(f"{theirs}K")
    expect(other.get_by_role("button", name=title, exact=True).first).to_be_visible()
    other.keyboard.press("?")
    expect(other.locator("[data-keyboard-sheet] [data-key-row='mod+K'] kbd")).to_have_text(f"{theirs}K")
    other.close()


def sheet_document_once(page, title: str) -> None:
    # R14 of the polish audit: the sheet read as a form of bordered fields. The
    # title is page type and edited in place, the notes are a field with no
    # border that grows and shows Markdown once left, the checklist adds in its
    # own last row and Enter opens the next, and travel says when in words.
    step("sheet: a 22 px title, notes that grow and render, an add row that opens the next, travel in words")
    pane = page.locator("[data-task-sheet]")
    page.get_by_role("button", name=title, exact=True).first.click()
    field = pane.get_by_label("Title", exact=True)
    expect(field).to_have_value(title)
    look = field.evaluate("el => [el.tagName, getComputedStyle(el).fontSize, getComputedStyle(el).borderTopWidth]")
    assert look == ["TEXTAREA", "22px", "0px"], f"the title is {look}"
    notes, written = pane.locator("[data-notes-field]"), pane.locator("[data-notes-view]")
    expect(notes.or_(written)).to_be_visible()
    (written if written.count() else notes).click()
    expect(notes).to_be_focused()
    expect(notes).to_have_attribute("placeholder", "Write here. Markdown works.")
    assert notes.evaluate("el => getComputedStyle(el).borderTopWidth + ' ' + getComputedStyle(el).resize") == "0px none"
    notes.fill("One line")
    low = notes.bounding_box()["height"]
    notes.fill("**Four** lines\nof notes\nthat grow\nthe field")
    tall = notes.bounding_box()["height"]
    assert tall > low + 40, f"the notes field is {tall} px tall with four lines, {low} px with one"
    pane.get_by_role("heading", name="Checklist", exact=True).click()
    expect(pane.locator("[data-notes-view] strong")).to_have_text("Four")
    checklist = pane.get_by_role("region", name="Checklist", exact=True)
    had = checklist.get_by_role("checkbox").count()
    pane.get_by_role("button", name="Add item", exact=True).click()
    line = pane.get_by_label("New checklist item", exact=True)
    expect(line).to_be_focused()
    for item in ("First item", "Second item"):
        line.fill(item)
        line.press("Enter")
        expect(pane.get_by_role("checkbox", name=f"Done: {item}", exact=True)).to_be_visible()
        expect(line).to_be_focused()
        expect(line).to_have_value("")
    line.press("Escape")
    expect(pane.get_by_label("Title", exact=True)).to_have_value(title)
    expect(pane.get_by_role("button", name="Add item", exact=True)).to_be_visible()
    expect(checklist.get_by_text(re.compile(rf"^\d+ of {had + 2}$"))).to_be_visible()
    stamp = pane.get_by_role("region", name="Travel", exact=True).locator("time").first
    expect(stamp).to_have_text(re.compile(r"^Today, \d"))
    assert re.search(r"\d{4}", stamp.get_attribute("title") or ""), f"the tooltip {stamp.get_attribute('title')!r} has no year"

    # Change project is an action, so it is in the menu, and it opens the picker.
    expect(pane.get_by_role("button", name="Change project", exact=True)).to_have_count(0)
    pane.get_by_role("button", name="More actions", exact=True).click()
    page.get_by_role("menuitem", name="Change project", exact=True).click()
    expect(page.get_by_role("listbox")).to_be_visible()
    page.keyboard.press("Escape")
    expect(page.get_by_role("listbox")).to_have_count(0)
    expect(pane.get_by_role("combobox", name="Project", exact=True)).to_be_visible()
    for item in ("First item", "Second item"):
        pane.get_by_role("button", name=f"Remove {item}", exact=True).click()
        expect(pane.get_by_role("checkbox", name=f"Done: {item}", exact=True)).to_have_count(0)
    pane.get_by_role("button", name="Close", exact=True).click()
    pane.get_by_role("button", name="Discard", exact=True).click()
    expect(pane).to_be_hidden()


def title_flight_once(page, title: str) -> None:
    # R20 of the polish audit: the sheet arrived from nowhere. The row's title
    # flies to the sheet's and lands on its first line; nothing flies under
    # reduced motion.
    step("sheet: the row's title flies onto the sheet's title, and not under reduced motion")
    watch = """() => { window.__flight = null; const t0 = performance.now();
        const look = () => { const g = document.querySelector('[data-title-flight]');
            if (g) { const r = g.getBoundingClientRect(); window.__flight = [r.left, r.top, r.height]; }
            if (performance.now() - t0 < 1500) requestAnimationFrame(look); };
        requestAnimationFrame(look); }"""
    pane = page.locator("[data-task-sheet]")
    opener = page.get_by_role("button", name=title, exact=True).first
    for motion in ("no-preference", "reduce"):
        page.emulate_media(reduced_motion=motion)
        page.evaluate(watch)
        opener.click()
        field = pane.get_by_label("Title", exact=True)
        expect(field).to_have_value(title)
        page.wait_for_timeout(700)
        expect(page.locator("[data-title-flight]")).to_have_count(0)
        assert field.evaluate("el => getComputedStyle(el).opacity") == "1"
        last = page.evaluate("window.__flight")
        if motion == "reduce":
            assert last is None, f"under reduced motion the title flew: {last}"
        else:
            assert last, "the row's title did not fly to the sheet"
            box = field.evaluate("el => { const r = el.getBoundingClientRect(), s = getComputedStyle(el);"
                                 " return [r.left + parseFloat(s.paddingLeft), r.top + parseFloat(s.paddingTop)]; }")
            assert abs(last[0] - box[0]) < 4 and abs(last[1] - box[1]) < 6, f"the title landed at {last}, the field's text is at {box}"
        page.keyboard.press("Escape")
        expect(pane).to_have_count(0)
    page.emulate_media(reduced_motion="no-preference")


def filter_sets_once(page) -> None:
    # A save's reply once reached the board as a dict its handler refused, and
    # a second set met a sort key that gave nothing: the dialog said it could
    # not save a set the server had kept. Two sets, so the sort compares.
    trigger = page.locator("button[aria-label^='Saved filters']").filter(visible=True).first
    dialog = page.locator("[role=dialog][data-state=open]")

    def priority(value: str) -> None:
        page.get_by_role("button", name=re.compile(r"^Filter( \d+)?$")).filter(visible=True).first.click()
        panel = page.locator("[data-filter-panel]")
        panel.get_by_role("listbox", name="Priority", exact=True).get_by_role(
            "option", name=re.compile(f"^{value} ")).click()
        # The popover stays open for the next pick; a menu opened over it would be dismissed with it.
        page.keyboard.press("Escape")
        expect(panel).to_have_count(0)

    def name_it(item: str, name: str) -> None:
        trigger.click()
        page.get_by_role("menuitem", name=item).click()
        dialog.get_by_placeholder("My open work").fill(name)
        dialog.get_by_role("button", name="Save", exact=True).click()
        expect(dialog).to_have_count(0)
        expect(trigger).to_have_attribute("aria-label", f"Saved filters: {name}")

    step("board: two filter sets save, and one renames")
    page.goto(f"{BASE}/board")
    settle(page, "/board", "Board")
    priority("High")
    name_it("Save filters as", "High ones")
    priority("Low")
    name_it("Save filters as", "Low ones")
    name_it("Rename", "Low priority")
    # The board keeps its filters on the account 800 ms after a change.
    page.wait_for_timeout(1500)

    step("board: both sets read back after a reload, and All tasks clears the filters")
    page.reload()
    settle(page, "/board", "Board")
    expect(trigger).to_have_attribute("aria-label", "Saved filters: Low priority")
    trigger.click()
    expect(page.get_by_role("menuitemradio")).to_have_text(
        [re.compile("^All tasks"), re.compile("^High ones"), re.compile("^Low priority")])
    # Later steps want no filter, so wait for the account to hold none.
    with page.expect_response(lambda r: called(r.url, "SetBoardFilters")):
        page.get_by_role("menuitemradio", name="All tasks").click()
    expect(trigger).to_have_attribute("aria-label", "Saved filters: All tasks")


def filter_panel_once(page) -> None:
    # Issue #93: a filter was a menu trip a facet, no value said how many tasks
    # it had, Due was no facet and a facet typed into search matched nothing.
    # One popover holds every facet now, and a value's count is what picking it
    # leaves on the board. A row's role is its step's owner (#194).
    step("board: the Filter popover lists every facet with counts, and a pick leaves that many")
    project_id = ((api(page, "ListProjects", {}) or [{}])[0]).get("__jid", "")
    on = {st["name"]: st["id"] for st in api(page, "GetFlowLine", {"with_counts": False}) or []}
    late = time.strftime("%Y-%m-%d", time.localtime(time.time() - 3 * 86400))
    made = [api(page, "CreateTask", {"title": title, "project_id": project_id, "step_id": on[where], **more})
            for title, where, more in (("Facet late and high", WORK, {"due_date": late, "priority": "High"}),
                                       ("Facet undated", "Design", {}))]
    page.goto(f"{BASE}/board")
    settle(page, "/board", "Board")
    opener = page.get_by_role("button", name=re.compile(r"^Filter( \d+)?$")).filter(visible=True).first
    panel = page.locator("[data-filter-panel]")
    count = page.locator("[data-filter-panel] [data-panel-count]")
    chips = page.locator("button.toolbar-filter[aria-label^='Clear the']").filter(visible=True)
    row = lambda title: page.locator("[data-task-open]").filter(has_text=title).filter(visible=True)

    def value(facet: str, name: str):
        return panel.get_by_role("listbox", name=facet, exact=True).get_by_role("option", name=re.compile(f"^{name} "))

    def said(option) -> int:
        return int(option.locator("[data-facet-count]").inner_text())

    def leaves(wanted: int) -> None:
        # "3 open, 1 done, 9 hidden": the tasks on the board are the first two.
        deadline = time.time() + 15
        while True:
            shown = sum(int(n) for n in re.findall(r"(\d+) (?:open|done)", count.inner_text()))
            if shown == wanted:
                return
            assert time.time() < deadline, f"the value said {wanted} tasks, the board shows {count.inner_text()!r}"
            page.wait_for_timeout(100)

    opener.click()
    for facet in ("Role", "Priority", "Due", "Estimate"):
        expect(panel.get_by_role("listbox", name=facet, exact=True)).to_be_visible()
    expect(panel.get_by_role("listbox", name="Due", exact=True).get_by_role("option")).to_have_text(
        [re.compile("^Overdue"), re.compile("^This week"), re.compile("^No date")])
    options = panel.get_by_role("option")
    assert options.count() == panel.locator("[role=option] [data-facet-count]").count() >= 9, \
        f"{options.count()} values, {panel.locator('[role=option] [data-facet-count]').count()} of them counted"
    expect(panel.get_by_role("listbox", name="Role", exact=True).get_by_role("option")).to_have_text(
        [re.compile(f"^{who}") for who in ("Product Engineer", "Model Pilot Engineer", "Architect",
                                            "Model Oversight Engineer")])
    # Two picks, a role and a priority: the popover stays open between them.
    for facet, name in (("Role", "Model Pilot Engineer"), ("Priority", "High")):
        option = value(facet, name)
        wanted = said(option)
        assert wanted >= 1, f"{facet} {name} counts {wanted} tasks, and one was made for it"
        option.click()
        expect(option).to_have_attribute("aria-selected", "true")
        expect(panel).to_be_visible()
        leaves(wanted)
    expect(row("Facet late and high")).to_be_visible()
    expect(row("Facet undated")).to_have_count(0)
    expect(chips).to_have_count(2)
    page.keyboard.press("Escape")
    expect(panel).to_have_count(0)
    expect(opener).to_be_focused()

    step("board: the popover works from the keyboard, and picking the held value lets it go")
    opener.focus()
    page.keyboard.press("Enter")
    expect(panel).to_be_visible()
    focused = lambda: page.evaluate("""() => { const a = document.activeElement, box = a.closest('[role=listbox]');
        return [a.getAttribute('role'), box && box.getAttribute('aria-label'), a.getAttribute('aria-selected')]; }""")
    assert focused() == ["option", "Role", "true"], f"the popover opened with the focus on {focused()}"
    page.keyboard.press("Space")
    expect(value("Role", "Model Pilot Engineer")).to_have_attribute("aria-selected", "false")
    page.keyboard.press("Tab")
    assert focused() == ["option", "Priority", "true"], f"Tab went to {focused()}"
    page.keyboard.press("End")
    assert focused() == ["option", "Priority", "false"], f"End went to {focused()}"
    page.keyboard.press("Home")
    page.keyboard.press("Enter")
    expect(value("Priority", "High")).to_have_attribute("aria-selected", "false")
    expect(chips).to_have_count(0)

    step("board: Due is a filter the account keeps")
    overdue = value("Due", "Overdue")
    wanted = said(overdue)
    kept = lambda r: called(r.url, "SetBoardFilters") and "overdue" in (r.request.post_data or "")
    with page.expect_response(kept):
        overdue.click()
        leaves(wanted)
    page.reload()
    settle(page, "/board", "Board")
    expect(page.get_by_role("button", name="Clear the due filter", exact=True)).to_be_visible()
    expect(row("Facet late and high")).to_be_visible()
    expect(row("Facet undated")).to_have_count(0)
    let_go = lambda r: called(r.url, "SetBoardFilters") and "overdue" not in (r.request.post_data or "")
    with page.expect_response(let_go):
        page.get_by_role("button", name="Clear the due filter", exact=True).click()
    expect(row("Facet undated")).to_be_visible()

    step("board: a facet typed into search filters, and is not saved")
    saves: list[str] = []
    listen = lambda r: saves.append(r.url) if called(r.url, "SetBoardFilters") else None
    page.on("request", listen)
    search = page.locator("[data-board-search]").filter(visible=True).first
    for typed, shown, hidden in (("role:pilot priority:high", "Facet late and high", "Facet undated"),
                                 ("due:none role:\"architect\"", "Facet undated", "Facet late and high"),
                                 ("due:overdue facet", "Facet late and high", "Facet undated")):
        search.fill(typed)
        expect(row(shown)).to_be_visible()
        expect(row(hidden)).to_have_count(0)
    search.fill("role:")
    expect(row("Facet undated")).to_be_visible()
    expect(row("Facet late and high")).to_be_visible()
    expect(chips).to_have_count(0)
    page.wait_for_timeout(1500)
    page.remove_listener("request", listen)
    assert not saves, f"typing a facet saved the board's filters {len(saves)} times"
    search.fill("")
    for task in made:
        api(page, "DeleteTask", {"task_id": task["id"]})


def roadmap_open(page) -> None:
    # The roadmap has no title of its own: its project tab says where we are.
    expect(page.get_by_role("link", name="Roadmap", exact=True)).to_have_attribute("aria-current", "page")


def settings_at(page, tab: str):
    # Settings is a window over the page (R13): an old /workspace?tab= link
    # opens it on that section, so a bookmark and the GitHub App still land.
    page.goto(f"{BASE}/workspace?tab={tab}")
    shown = OLD_TABS.get(tab, tab)
    window = page.locator(f"[data-settings=window][data-section={shown}]")
    expect(window.locator(f"[data-settings-pane={shown}]")).to_be_visible()
    return window


def project_tab(page, pid: str):
    # A project's Settings tab (#291 item 13): its address picks the project.
    page.goto(f"{BASE}/project?id={urllib.parse.quote(pid)}")
    shown = page.locator(f"[data-project-settings='{pid}']")
    expect(shown).to_be_visible()
    expect(page).to_have_url(re.compile(r"/project$"))
    return shown


def agent_settings(page):
    # The keys, the limit and What is sent are the Agents page's Settings tab
    # (#291 item 14), where Settings › AI went.
    page.goto(f"{BASE}/ai?tab=settings")
    shown = page.locator("[data-agent-settings]")
    expect(shown).to_be_visible()
    return shown


# The two Settings tabs of #291 (items 13 and 14), and what says each has loaded.
SHOWN = {"/ai?tab=settings": "[data-agent-settings] [data-ready-item]",
         "/project": "[data-project-settings] [data-ready-item]"}


# The old Workspace and AI tabs, and the Settings section each opens now.
OLD_TABS = {"organization": "general", "people": "general", "preferences": "appearance"}
SETTINGS_KEYS = ("general", "projects", "roles", "github", "mcp", "appearance", "account")


def first_report(answer: dict) -> dict:
    """The one view a walker reported, wherever its reply keeps it."""
    fields = answer["data"].get("fields") or {}
    return (fields if "reports" in fields else answer["data"])["reports"][0]


def coding_github(contents: str | None = None):
    """Answers the GitHub connection of a server that runs coding agents, holding `contents` if given."""
    def answer(route) -> None:
        real = route.fetch()
        data = real.json()
        view = first_report(data)
        held = view["github"] if "github" in view else view
        held["sandbox_ready"] = True
        if contents is not None:
            held["contents"] = contents
        route.fulfill(response=real, json=data)
    return answer


def stand_in_agents(page, **world) -> dict:
    """Stands in a server that can run agents, which the gated one cannot, and answers the dict that says
    how it is: change it and the next read of the page sees that. A `key_last` of None keeps the real keys."""
    world = {"started": True, "key_last": "7788", "refused_at": "", "sandbox": True, "secrets": True,
             "runs": 0, "tokens": 0, "came_on": [], "rows": [], **world}

    def held(change):
        def answer(route) -> None:
            real = route.fetch()
            data = real.json()
            change(first_report(data))
            route.fulfill(response=real, json=data)
        return answer

    def keys(view: dict) -> None:
        view.update({"sandbox_ready": world["sandbox"], "secrets_ready": world["secrets"],
                     "tokens_today": world["tokens"], "daily_tokens": 500000})
        view["providers"][0]["refused_at"] = world["refused_at"]
        if world["key_last"] is not None:
            view["providers"][0].update({"connected": bool(world["key_last"]), "key_last": world["key_last"]})

    page.route("**/ListAiKeys", held(keys))
    page.route("**/GetAiSettings", held(lambda v: v.update({"enabled": world["started"], "came_on": world["came_on"]})))
    page.route("**/ListAgentRuns", held(lambda v: v.update({"runs_today": world["runs"], "rows": world["rows"]})))
    # What the page asks a model's maker after a key is saved. Answered here and never
    # sent on: the server would ask the maker itself about a made-up key.
    page.route("**/TestProvider", lambda route: route.fulfill(
        json={"ok": True, "data": {"fields": {}, "reports": [{"ok": True}]}}))
    return world


# What the page says in each state (#222): the bar's title and button, and the line over the roles.
AGENT_STATES = {
    "on": ({}, "Your agents run on Claude", "Change agent", r"^Always on\. An agent starts by itself"),
    "refused": ({"refused_at": "2026-12-21T08:00:00Z"}, "Anthropic refused this key", "Replace key",
                r"^Waiting for a working key\.$"),
    "runs": ({"runs": 50}, "All 50 runs for today are used", "Change agent", r"^Paused until \d"),
    "tokens": ({"tokens": 512000}, "Today's 500,000 tokens are used", "Change limit", r"^Paused until \d"),
    "ready": ({"started": False}, "Your key is saved. Start your agents", "Start agents",
              r"^They wait for you to start them\."),
    "no-key": ({"started": False, "key_last": ""}, "Add a key and your agents start working", "Start agents",
               r"^They wait for a key\."),
    "no-secrets": ({"started": False, "key_last": "", "secrets": False}, "This server can't keep a key yet", "",
                   r"^They wait for a key\."),
    "no-host": ({"started": False, "key_last": "", "sandbox": False}, "This server can't run agents yet", "",
                r"^They can't start on this server\."),
}


CLAUDE_EDITS = ("On Building it changes files and runs commands, and asks you on the task before "
                "anything that does more than read.")


def agent_may(where) -> None:
    """What is sent says what an agent may do (#234): only Building edits, and Codex does not ask."""
    may = where.locator("[data-agent-may]")
    expect(may.get_by_role("listitem")).to_have_text([
        "On Building, change files in its copy and run commands. On every other step, read its copy and never "
        "change it.",
        "Claude runs commands that only read without asking, and asks on the task before anything else. "
        "Off Building, that ask is refused.",
        "Codex asks nothing before an edit or a command: the sandbox holds it.",
        "Flowline shows you the whole change. Once you say yes, it pushes a branch of its own and opens a pull "
        "request, with its GitHub App.",
        "Everyone who signs in to this workspace sees the change on the task, even someone who cannot open the "
        "repository.",
    ])
    expect(where.get_by_text("The chat creates a task, moves one or sets its due date or pull request link when you ask it to. It changes no file.", exact=True)).to_be_visible()


def ai_bar_once(page) -> None:
    # #222: agents are always on, so the page has no switch. One bar says that
    # they run, or the one reason nothing does, with what puts it right.
    step("ai: one bar leads Agents and Activity, not Settings, with no switch, and this server's says it can't run agents yet")
    page.goto(f"{BASE}/ai?tab=runs")
    tabs = page.get_by_role("tablist", name="Agents view", exact=True)
    expect(tabs.get_by_role("tab")).to_have_text(["Agents", "Activity", "Settings"])
    expect(tabs.get_by_role("tab", name="Activity", exact=True)).to_have_attribute("aria-selected", "true")
    bar = page.locator("[data-ai-state]")
    for tab in ("Agents", "Activity"):
        tabs.get_by_role("tab", name=tab, exact=True).click()
        expect(bar).to_have_count(1)
        expect(bar).to_have_attribute("data-ai-state", "no-host")
        expect(bar.get_by_role("heading", name="This server can't run agents yet", exact=True)).to_be_visible()
        expect(page.locator("main").get_by_role("switch")).to_have_count(0)
    # The Settings tab lists what is missing itself (#291 item 14), so no bar leads it.
    tabs.get_by_role("tab", name="Settings", exact=True).click()
    expect(page.locator("[data-agent-settings]")).to_be_visible()
    expect(bar).to_have_count(0)
    tabs.get_by_role("tab", name="Activity", exact=True).click()
    expect(bar).to_have_count(1)
    head, row = tabs.bounding_box(), bar.bounding_box()
    assert head["y"] + head["height"] <= row["y"], "the bar is above the header's Agents and Activity"
    expect(page.get_by_role("tab", name="Key", exact=True)).to_have_count(0)
    # #195: the roles' AI responsibilities went with the review runner.
    expect(page.get_by_role("region", name="Responsibilities", exact=True)).to_have_count(0)

    step("ai: the bar says that agents run or the one reason nothing does, on a desktop and a phone")
    world = stand_in_agents(page)
    was = dict(world)
    caption = page.locator("[data-agents-caption]")
    for name, (change, title, act, line) in AGENT_STATES.items():
        world.clear()
        world.update({**was, **change})
        page.set_viewport_size({"width": 1280, "height": 900})
        page.goto(f"{BASE}/ai")
        for width in (1280, 390):
            page.set_viewport_size({"width": width, "height": 844 if width == 390 else 900})
            expect(bar).to_have_attribute("data-ai-state", name)
            expect(bar.get_by_role("heading", name=title, exact=True)).to_be_visible()
            expect(caption).to_have_text(re.compile(line))
            acts = bar.get_by_role("button").filter(has_not_text="What is sent")
            shown = [t for t in acts.all_inner_texts() if t.strip()]
            assert (act in shown) if act else shown == [], f"the bar in {name} offers {shown}, not {act!r}"
            wide = page.evaluate("document.documentElement.scrollWidth")
            assert wide <= width, f"the bar in {name} makes a {width} px page {wide} px wide"
            assert page.evaluate(DASHED, "[data-ai-state]") == [], f"the bar in {name} has a dashed edge"
            if width == 390:
                found = page.evaluate(SHORT_TARGETS, "[data-ai-state]")
                assert not found["short"], f"the bar in {name} has controls under 44 px on a phone: {found}"
        said = bar.inner_text()
        if name in ("runs", "tokens"):
            # A landing past a limit gets no run and none is made up later, so it never says one waits.
            assert "Tasks that land now get no run." in said and "wait" not in said and "queue" not in said, said
        if name in ("ready", "no-key"):
            assert "Anthropic bills you, and sees the task, the code an agent reads and the changes it makes." in said, said
            # #234: what the agent does on Building is said before anyone presses Start agents.
            assert CLAUDE_EDITS in said, said
        if name == "on":
            assert "On Building an agent changes files and opens a pull request once you say yes." in said, said
        assert "changes no file" not in page.locator("main").inner_text(), f"the page in {name} says a run changes no file"
        if name in ("on", "refused", "runs", "tokens"):
            expect(bar.locator("[data-ai-key='7788'] [data-ai-fact='Anthropic key']")).to_contain_text("ends in 7788")
            expect(bar.locator("[data-ai-fact=Model]")).to_contain_text("Sonnet 5.5")
        expect(page.locator("main").get_by_role("switch")).to_have_count(0)
    page.set_viewport_size({"width": 1280, "height": 900})

    step("ai: the bar's button opens the key on the Settings tab, open, saying what stops the agents")
    world.clear()
    world.update({**was, "refused_at": "2026-12-21T08:00:00Z"})
    page.goto(f"{BASE}/ai")
    bar.get_by_role("button", name="Replace key", exact=True).click()
    window = page.locator("[data-agent-settings]")
    expect(page.get_by_role("tab", name="Settings", exact=True)).to_have_attribute("aria-selected", "true")
    expect(page.locator("[data-settings=window]")).to_have_count(0)
    row = window.locator("[data-key-row=anthropic]")
    expect(row).to_contain_text("•••• 7788")
    expect(row.locator("[data-key-refused]")).to_have_text("Refused by Anthropic")
    expect(row).to_contain_text("Runs four roles and the chat. Remove the key to stop them.")
    expect(window.get_by_role("switch")).to_have_count(0)
    expect(row).to_contain_text("Anthropic bills you, and sees the task, the code an agent reads and the changes it makes.")
    expect(window.locator("[data-ready-item=key]")).to_have_attribute("data-done", "false")
    # The walker is the real one: this workspace holds no key, so it takes nothing away.
    world.update({"key_last": "", "refused_at": "", "started": False})
    row.get_by_role("button", name="Remove key", exact=True).click()
    expect(page.get_by_text("Key removed. Your agents have stopped.", exact=True)).to_be_visible()
    expect(row).to_contain_text("Adding one starts your agents.")
    page.get_by_role("tab", name="Agents", exact=True).click()
    expect(bar).to_have_attribute("data-ai-state", "no-key")

    step("ai: a key refused while a run is open changes the bar by itself")
    line = {**stood_run("t"), "status": "running", "finished_at": "", "task_title": "Built by AI", "project_name": "CI"}
    world.clear()
    world.update({**was, "rows": [line]})
    page.goto(f"{BASE}/ai")
    expect(bar).to_have_attribute("data-ai-state", "on")
    world.update({"refused_at": "2026-12-21T08:00:00Z", "rows": [{**line, "status": "failed"}]})
    expect(bar).to_have_attribute("data-ai-state", "refused", timeout=15_000)
    page.unroute_all(behavior="wait")

    step("ai: What is sent is on the Settings tab too")
    window = agent_settings(page)
    opener = window.get_by_role("button", name=re.compile("^What is sent"))
    expect(opener).to_have_attribute("aria-expanded", "false")
    opener.click()
    expect(window.get_by_text("The task's title, notes and checklist.", exact=True)).to_be_visible()
    agent_may(window)


def start_agents_once(page) -> None:
    # #222: the first key starts the agents, in one step, with what it means
    # beside the field. A key saved before asks for the press alone. The coding
    # agent is picked there too, Claude or Codex and nothing that does not run.
    step("ai: the first visit asks for a key, says what it means and what is sent, and Start agents refuses in place")
    world = stand_in_agents(page, started=False, key_last="")
    sent: list[dict] = []
    page.on("request", lambda r: sent.append(r.post_data_json["fields"]) if r.url.endswith("/StartAgents") else None)
    page.goto(f"{BASE}/ai")
    card = page.locator("[data-ai-state]")
    field = card.get_by_label("Anthropic API key", exact=True)
    start = card.get_by_role("button", name="Start agents", exact=True)
    expect(field).to_have_attribute("type", "password")
    expect(start).to_be_disabled()
    terms = card.get_by_role("button", name="What is sent", exact=True)
    expect(terms).to_have_attribute("aria-expanded", "false")
    terms.click()
    expect(card.get_by_text("The task's title, notes and checklist.", exact=True)).to_be_visible()
    expect(card.get_by_text("An agent's part goes to its maker: Anthropic for Claude, OpenAI for Codex.", exact=False)).to_be_visible()
    agent_may(card)
    terms.click()
    picks = card.get_by_role("group", name="Coding agent", exact=True)
    expect(picks.get_by_role("button")).to_have_text(["Claude", "Codex"])
    expect(picks.get_by_role("button", name="Claude", exact=True)).to_have_attribute("aria-pressed", "true")
    picks.get_by_role("button", name="Codex", exact=True).click()
    expect(card.get_by_label("OpenAI API key", exact=True)).to_have_value("")
    expect(card).to_contain_text("OpenAI bills you, and sees the task, the code an agent reads and the changes it makes.")
    expect(card).to_contain_text("On Building it changes files and runs commands without asking. "
                                 "You see the whole change before it is pushed.")
    expect(card).to_contain_text("The chat stays on Claude and needs an Anthropic key of its own.")
    expect(card).to_have_attribute("data-ai-state", "no-key")
    picks.get_by_role("button", name="Claude", exact=True).click()
    # The refusal is the gated server's own answer: it has no sandbox host.
    key = "sk-ant-gate-browser-0123456789"
    field.fill(key)
    start.click()
    expect(card.get_by_role("alert")).to_contain_text("This server is not set up to run agents.")
    assert sent == [{"runner": "claude", "api_key": key}], f"Start agents sent {[sorted(x) for x in sent]}"
    expect(card).to_have_attribute("data-ai-state", "no-key")

    step("ai: a key that is taken starts every agent, and the card becomes the bar")

    def begin(route) -> None:
        real = route.fetch()
        data = real.json()
        view = first_report(data)
        view.clear()
        view.update({"ok": True, "enabled": True, "enabled_at": "2026-12-21T08:00:00Z"})
        world.update({"started": True, "key_last": "6789"})
        route.fulfill(response=real, json=data)

    page.route("**/StartAgents", begin)
    field.fill(key)
    start.click()
    expect(page.get_by_text("Your agents have started", exact=True)).to_be_visible()
    expect(card).to_have_attribute("data-ai-state", "on")
    expect(card.locator("[data-ai-fact='Anthropic key']")).to_contain_text("ends in 6789")
    expect(field).to_have_count(0)
    assert key not in page.content(), "the page still holds the key after it was saved"

    step("ai: a key saved before waits for the press alone, and says so")
    world.update({"started": False, "key_last": "7788"})
    page.reload()
    expect(card).to_have_attribute("data-ai-state", "ready")
    expect(card).to_contain_text("Anthropic key ends in 7788")
    expect(field).to_have_count(0)
    expect(card.get_by_role("button", name="Change key", exact=True)).to_be_visible()
    # #291 item 14: every key button lands on that key's field, on the Settings tab.
    card.get_by_role("button", name="Change key", exact=True).click()
    field_open = page.locator("[data-agent-settings] [data-key-row=anthropic]").get_by_label("Anthropic API key", exact=True)
    expect(field_open).to_be_visible()
    page.get_by_role("tab", name="Agents", exact=True).click()
    expect(card).to_have_attribute("data-ai-state", "ready")
    sent.clear()
    start.focus()
    page.keyboard.press("Enter")
    expect(card).to_have_attribute("data-ai-state", "on")
    assert sent == [{"runner": "claude", "api_key": ""}], f"Start agents sent {sent}"

    step("ai: agents that were off before say once that they came on")
    world.update({"came_on": ["Architect", "Product Engineer"]})
    page.reload()
    note = page.locator("[data-came-on]")
    expect(note).to_contain_text("The Architect and Product Engineer agents were off. They run from now on")
    with page.expect_response("**/SeenAlwaysOn") as told:
        note.get_by_role("button", name="Got it", exact=True).click()
    assert first_report(told.value.json()).get("ok") is True, "the note was not marked as read"
    expect(note).to_have_count(0)
    page.unroute_all(behavior="wait")


def role_agents(page) -> list:
    """The workspace's agents as ListAgents reports them, and the steps' owners."""
    owners = sorted({st["owner"] for st in api(page, "GetFlowLine", {"with_counts": False})
                     if st["owner"] and st["owner"] != "anyone"})
    return api(page, "ListAgents", {}) or [], owners


def builder_agent(page) -> dict:
    # The agent of the role that owns the gate's work step.
    work = {st["name"]: st for st in api(page, "GetFlowLine", {"with_counts": False})}[WORK]["id"]
    return next(a for a in role_agents(page)[0] if work in a["steps"])


# Where a seeded line's runs may change files: Building, and Final check's one cleanup.
EDITS = {WORK: WORK, HANDOFF: f"{HANDOFF}'s one cleanup (on a project that runs on its own)"}


def edit_places(agent: dict, steps: dict) -> list:
    return [EDITS[steps[sid]] for sid in agent["steps"] if steps[sid] in EDITS]


def role_row(page, agent: dict):
    return page.locator(f"[data-agent-row='{agent['id']}']")


def skill_pane(page, agent: dict):
    """Pick the role in the list, and its skill file beside it."""
    role_row(page, agent).get_by_role("button", name=agent["name"], exact=True).click()
    pane = page.locator(f"[data-skill='{agent['id']}']")
    expect(pane.get_by_role("heading", name=agent["name"], exact=True).first).to_be_visible()
    return pane


def ai_agents_once(page) -> None:
    # #196: each role that owns a step has an agent of its own, made by the
    # seed. #222: none has a switch, and the page is the four roles beside the picked one's skill file,
    # which starts as Flowline's own text for that role, a section a step.
    step("ai: the page opens on Agents, one row for each role that owns a step, with no switch")
    page.goto(f"{BASE}/ai")
    expect(page.get_by_role("heading", name="Agents", exact=True)).to_be_visible()
    expect(page.get_by_role("tab", name="Agents", exact=True)).to_have_attribute("aria-selected", "true")
    agents, owners = role_agents(page)
    rows = page.locator("[data-agent-row]")
    expect(rows).to_have_count(len(owners))
    names = rows.locator("button[id^=role-]").all_inner_texts()
    assert sorted(names) == owners and names == [a["name"] for a in agents], f"the rows {names} against the owners {owners}"
    expect(page.locator("main").get_by_role("switch")).to_have_count(0)

    step("ai: each role has a skill file of its own, Flowline's, with a section for each of its steps")
    steps = {st["id"]: st["name"] for st in api(page, "GetFlowLine", {"with_counts": False})}
    said = {}
    for agent in agents:
        pane = skill_pane(page, agent)
        expect(role_row(page, agent).locator("button[id^=role-]")).to_have_attribute("aria-current", "true")
        expect(pane.locator("[data-skill-source]")).to_have_text("Skill file. Flowline's version")
        for sid in agent["steps"]:
            expect(role_row(page, agent)).to_contain_text(steps[sid])
            expect(pane.get_by_text(f"When a task lands on {steps[sid]}", exact=True)).to_be_visible()
        expect(pane.get_by_label("Runs on Claude,", exact=True)).to_have_text("Sonnet 5.5")
        places = edit_places(agent, steps)
        rule = f"change files only on {' and '.join(places)}, and read only elsewhere" if places \
            else "read only, change nothing"
        expect(pane.locator("footer")).to_contain_text(f"one rule: {rule}.")
        expect(pane.locator("[data-agent-commands]")).to_have_count(1 if places else 0)
        said[agent["name"]] = agent["prompt"]
    assert len(set(said.values())) == len(agents), f"two roles share one skill file: {sorted(said)}"
    assert any(edit_places(a, steps) for a in agents), "no role's runs may change files"
    expect(page.locator("[data-skill]")).to_have_count(1)

    step("ai: the canvas is gone, and an old link to it opens Agents")
    expect(page.get_by_role("link", name="Open canvas", exact=True)).to_have_count(0)
    page.goto(f"{BASE}/agent?id={urllib.parse.quote(agents[0]['id'])}")
    page.wait_for_url("**/ai")
    expect(rows).to_have_count(len(owners))

    step("ai: the keys and the daily limit are the Settings tab, which old Key, Models and AI links open")
    for old in ("/ai?tab=key", "/ai?tab=models", "/workspace?tab=ai", "/workspace?tab=key"):
        page.goto(f"{BASE}{old}")
        window = page.locator("[data-agent-settings]")
        for maker in ("Anthropic", "OpenAI"):
            expect(window.get_by_text(f"{maker} key", exact=True)).to_be_visible()
        expect(window.get_by_label("Daily token limit", exact=True)).to_be_visible()
        expect(page.get_by_role("tab", name="Settings", exact=True)).to_have_attribute("aria-selected", "true")
        expect(page.locator("[data-settings=window]")).to_have_count(0)
    page.get_by_role("tab", name="Agents", exact=True).click()
    expect(page.get_by_role("tab", name="Agents", exact=True)).to_have_attribute("aria-selected", "true")
    expect(page.get_by_role("link", name=re.compile(r"^Agents")).first).to_have_attribute("aria-current", "page")


def skill_file_once(page) -> None:
    # #222: a role's skill file is one text its workspace may edit. Nothing is
    # sent before Save, an edit in hand is kept while another role or page is
    # open, and Flowline's own version can always be taken back.
    step("ai: Edit opens the skill file in place, and Save shows once a word differs")
    agent = builder_agent(page)
    page.goto(f"{BASE}/ai")
    pane = skill_pane(page, agent)
    text = page.locator("#skill-text")
    edit = pane.get_by_role("button", name="Edit skill", exact=True)
    save = pane.get_by_role("button", name="Save", exact=True)
    more = pane.get_by_role("button", name="More for this skill file", exact=True)
    source = pane.locator("[data-skill-source]")
    at = page.locator("[data-agents]").bounding_box()
    expect(text).to_have_count(0)
    edit.click()
    expect(text).to_be_focused()
    expect(text).to_have_value(agent["prompt"])
    expect(save).to_have_count(0)
    expect(pane.get_by_role("button", name="Done", exact=True)).to_be_visible()
    ours = "# House rules\n\nLook for missing tests."
    text.fill(ours)
    expect(save).to_be_visible()
    expect(pane.locator("[data-skill-count]")).to_have_text(f"{len(ours)} of 8,000 characters")
    expect(role_row(page, agent).locator("[data-unsaved]")).to_be_visible()
    now = page.locator("[data-agents]").bounding_box()
    assert now == at, f"the panel moved as its file opened for editing: {at} to {now}"

    step("ai: an edit in hand is kept while another role, then another page, is open")
    other = next(a for a in role_agents(page)[0] if a["id"] != agent["id"])
    skill_pane(page, other)
    expect(text).to_have_count(0)
    page.get_by_role("link", name="Overview", exact=True).click()
    expect(page.get_by_role("heading", name="Overview", exact=True)).to_be_visible()
    page.get_by_role("link", name=re.compile("^Agents")).first.click()
    expect(role_row(page, agent).locator("[data-unsaved]")).to_be_visible()
    skill_pane(page, agent)
    expect(text).to_have_value(ours)

    step("ai: Save keeps the text, the role's steps and duty, and what another page saved meanwhile")
    fixed = {k: agent[k] for k in ("role_id", "steps", "duties")}
    api(page, "SaveAgent", {"agent_id": agent["id"], **fixed, "prompt": agent["prompt"],
                            "model": "anthropic:claude-haiku-5-5", "commands": ["make check"]})
    with page.expect_request("**/SaveAgent") as sent:
        save.click()
    fields = sent.value.post_data_json["fields"]
    assert {k: fields[k] for k in fixed} == fixed and fields["model"] == "anthropic:claude-haiku-5-5" \
        and fields["commands"] == ["make check"] and fields["prompt"] == ours, f"the save sent {fields}"
    expect(page.get_by_text(f"Saved the {agent['name']}'s skill file", exact=True)).to_be_visible()
    expect(text).to_have_count(0)
    expect(edit).to_be_focused()
    expect(source).to_have_text("Skill file. Edited by you")
    expect(role_row(page, agent).locator("[data-unsaved]")).to_have_count(0)
    page.reload()
    skill_pane(page, agent)
    expect(pane.get_by_text("House rules", exact=True)).to_be_visible()
    expect(pane.get_by_text("Look for missing tests.", exact=True)).to_be_visible()

    step("ai: a file over 8,000 characters is refused beside the text, which stays, and Discard drops it")
    edit.click()
    text.fill("x" * 8001)
    expect(text).to_have_attribute("aria-invalid", "true")
    save.click()
    expect(pane.get_by_role("alert")).to_have_text("This skill file has 8,001 characters. Keep it to 8,000.")
    expect(text).to_have_value("x" * 8001)
    text.fill(" ")
    expect(pane.get_by_role("alert")).to_have_count(0)
    save.click()
    expect(pane.get_by_role("alert")).to_contain_text("can't be empty")
    pane.get_by_role("button", name="Discard", exact=True).click()
    expect(text).to_have_count(0)
    expect(edit).to_be_focused()
    expect(pane.get_by_text("Look for missing tests.", exact=True)).to_be_visible()

    step("ai: the file downloads as Markdown, and a .md file replaces it once saved")
    more.click()
    with page.expect_download() as got:
        page.get_by_role("menuitem", name="Download as a .md file", exact=True).click()
    name = "-".join(agent["name"].lower().split()) + ".md"
    assert got.value.suggested_filename == name, f"the download is named {got.value.suggested_filename!r}"
    with open(got.value.path(), encoding="utf-8") as kept:
        assert kept.read() == ours + "\n", "the download is not the skill file"
    expect(page.get_by_role("menu")).to_have_count(0)
    more.click()
    with page.expect_file_chooser() as chooser:
        page.get_by_role("menuitem", name="Replace with a .md file", exact=True).click()
    expect(page.get_by_role("menu")).to_have_count(0)
    chooser.value.set_files({"name": "ours.md", "mimeType": "text/markdown", "buffer": b"# From a file\r\n\r\nOne line.\r\n"})
    expect(text).to_have_value("# From a file\n\nOne line.")
    expect(text).to_be_focused()
    assert builder_agent(page)["prompt"] == ours, "the file was saved before Save was pressed"
    pane.get_by_role("button", name="Discard", exact=True).click()
    expect(text).to_have_count(0)

    step("ai: Go back to Flowline's version fills the file in, and Save makes it Flowline's again")
    more.click()
    page.get_by_role("menuitem", name="Go back to Flowline's version", exact=True).click()
    expect(text).to_have_value(agent["starting"])
    expect(text).to_be_focused()
    save.click()
    expect(source).to_have_text("Skill file. Flowline's version")
    assert builder_agent(page)["prompt"] == agent["starting"] == agent["prompt"], "the role is not on Flowline's version"
    more.click()
    expect(page.get_by_role("menuitem")).to_have_text(["Replace with a .md file", "Download as a .md file"])
    page.keyboard.press("Escape")
    expect(page.get_by_role("menu")).to_have_count(0)


def allowed_commands_once(page) -> None:
    # #276's first real run: no page set an agent's allowed commands, so no run
    # could test its change. They sit under the skill file of a role whose runs
    # may change files, are edited as lines and saved alone.
    step("ai: Building's agent lists the commands it may run without asking, and a role that only reads has none")
    agent = builder_agent(page)
    steps = {st["id"]: st["name"] for st in api(page, "GetFlowLine", {"with_counts": False})}
    page.goto(f"{BASE}/ai")
    pane = skill_pane(page, agent)
    block = pane.locator(f"[data-agent-commands='{agent['id']}']")
    expect(block).to_contain_text(f"Its runs on {WORK} may run these without asking, such as the tests. "
                                  "Any other command waits for a person's yes, and is refused on a project "
                                  "that runs on its own.")
    expect(block.locator("code")).to_have_text(agent["commands"])
    agents = role_agents(page)[0]
    cleaner = next(a for a in agents if edit_places(a, steps) == [EDITS[HANDOFF]])
    # The cleanup runs only on a project that runs on its own, where nobody answers an ask.
    expect(skill_pane(page, cleaner).locator("[data-agent-commands]")).to_contain_text(
        f"Its runs on {EDITS[HANDOFF]} may run these without asking, such as the tests. "
        "Any other command is refused: nobody answers a run there.")
    if not cleaner["commands"]:
        expect(page.get_by_text("None yet, so no run can test its change.", exact=True)).to_be_visible()
    reader = next(a for a in agents if not edit_places(a, steps))
    skill_pane(page, reader)
    expect(page.locator("[data-agent-commands]")).to_have_count(0)

    step("ai: Edit commands opens them as lines, and a joined command is refused beside them, with nothing sent")
    pane = skill_pane(page, agent)
    edit = block.get_by_role("button", name="Edit commands", exact=True)
    text = page.locator("#commands-text")
    save = block.get_by_role("button", name="Save", exact=True)
    edit.click()
    expect(text).to_be_focused()
    expect(text).to_have_value("\n".join(agent["commands"]))
    expect(save).to_have_count(0)
    expect(block.get_by_role("button", name="Done", exact=True)).to_be_visible()
    text.fill("make check\nmake test && make lint")
    expect(block.locator("[data-commands-count]")).to_have_text("2 of 20")
    sent = []
    listen = lambda r: sent.append(r.url) if r.url.endswith("/SaveAgent") else None  # noqa: E731
    page.on("request", listen)
    save.click()
    expect(block.get_by_role("alert")).to_contain_text("Put each command on a line of its own")
    expect(text).to_have_attribute("aria-invalid", "true")
    expect(text).to_have_value("make check\nmake test && make lint")
    page.remove_listener("request", listen)
    assert not sent, f"a refused list was sent: {sent}"
    block.get_by_role("button", name="Discard", exact=True).click()
    expect(text).to_have_count(0)
    expect(edit).to_be_focused()

    step("ai: Save sends the commands alone, trimmed and once each, and they are there after a reload")
    before = builder_agent(page)
    edit.click()
    text.fill("python -m pytest\n  make check  \n\npython -m pytest")
    expect(block.locator("[data-commands-count]")).to_have_text("2 of 20")
    with page.expect_request("**/SaveAgent") as got:
        save.click()
    fields = got.value.post_data_json["fields"]
    assert fields["commands"] == ["python -m pytest", "make check"] and fields["prompt"] == before["prompt"] \
        and fields["model"] == before["model"] and fields["steps"] == before["steps"], f"the save sent {fields}"
    expect(page.get_by_text(f"Saved the {agent['name']}'s commands", exact=True)).to_be_visible()
    expect(text).to_have_count(0)
    expect(edit).to_be_focused()
    expect(block.locator("code")).to_have_text(["python -m pytest", "make check"])
    page.reload()
    skill_pane(page, agent)
    expect(block.locator("code")).to_have_text(["python -m pytest", "make check"])
    assert builder_agent(page)["commands"] == ["python -m pytest", "make check"], "the commands were not kept"
    fixed = {k: before[k] for k in ("role_id", "steps", "duties", "prompt", "model")}
    api(page, "SaveAgent", {"agent_id": agent["id"], **fixed, "commands": before["commands"]})


def agent_menus_once(page) -> None:
    # Issue #91: the agent forms' dropdowns were the browser's own, drawn unlike
    # every other menu. The role's model is the registry's menu, so the keyboard
    # and a phone are checked here.
    step("ai: the role's model is the app's own menu, and a pick saves it alone")
    agent = builder_agent(page)
    page.goto(f"{BASE}/ai")
    pane = skill_pane(page, agent)
    menu = pane.get_by_label("Runs on Claude,", exact=True)
    assert pane.locator("select").count() == 0, "the model is the browser's own dropdown"
    menu.focus()
    page.keyboard.press("Enter")
    rows = page.get_by_role("option")
    expect(rows).to_have_text(["Haiku 5.5", "Sonnet 5.5", "Opus 5.5"])
    page.keyboard.press("Escape")
    expect(page.get_by_role("listbox")).to_have_count(0)
    expect(menu).to_be_focused()
    menu.click()
    with page.expect_response("**/SaveAgent"):
        page.get_by_role("option", name="Opus 5.5", exact=True).click()
    expect(page.get_by_text(f"The {agent['name']} runs on Claude, Opus 5.5", exact=True)).to_be_visible()
    now = builder_agent(page)
    assert (now["model"], now["prompt"], now["commands"]) == ("anthropic:claude-opus-5-5", agent["prompt"], agent["commands"]), \
        f"picking a model changed more than the model: {now}"

    step("phone: the roles, then one role's skill file, and Agents goes back to its row")
    page.set_viewport_size({"width": 390, "height": 844})
    page.goto(f"{BASE}/ai")
    row = role_row(page, agent)
    expect(row).to_be_visible()
    expect(page.locator("[data-skill]")).to_be_hidden()
    skill_pane(page, agent)
    expect(row).to_be_hidden()
    back = pane.get_by_role("button", name="Agents", exact=True)
    expect(back).to_be_focused()
    menu.click()
    expect(rows).to_have_count(3)
    page.wait_for_timeout(300)
    box = page.get_by_role("listbox").bounding_box()
    assert box["x"] >= 0 and box["x"] + box["width"] <= 390 and box["y"] >= 0 and box["y"] + box["height"] <= 844, \
        f"the open list runs off a 390 px screen: {box}"
    found = page.evaluate(SHORT_TARGETS, "[role=listbox]")
    assert found["seen"] == 3 and not found["short"], f"a dropdown's rows answer for less than 44 px: {found}"
    page.keyboard.press("Escape")
    expect(page.get_by_role("listbox")).to_have_count(0)
    pane.get_by_role("button", name="Edit skill", exact=True).click()
    expect(page.locator("#skill-text")).to_be_focused()
    wide = page.evaluate("document.documentElement.scrollWidth")
    assert wide <= 390, f"the skill file makes a phone's page {wide} px wide"
    pane.get_by_role("button", name="Done", exact=True).click()
    back.click()
    expect(row).to_be_visible()
    expect(row.get_by_role("button", name=agent["name"], exact=True)).to_be_focused()
    page.set_viewport_size({"width": 1280, "height": 900})

    step("ai: with the chat docked the panel shows one side at a time, in the room it has")
    page.goto(f"{BASE}/ai")
    expect(page.locator("[data-skill]")).to_be_visible()
    page.keyboard.press("ControlOrMeta+/")
    expect(page.locator("[data-skill]")).to_be_hidden()
    expect(row).to_be_visible()
    page.keyboard.press("ControlOrMeta+/")
    expect(page.locator("[data-skill]")).to_be_visible()

    step("ai: the token limit is one field on the Settings tab, with no default model beside it")
    window = agent_settings(page)
    expect(window.get_by_label("Daily token limit", exact=True)).to_be_visible()
    expect(window.get_by_text("Default model", exact=False)).to_have_count(0)


def choose_agent_once(page) -> None:
    # #222: the roles can run on Codex as well as Claude. The bar moves all of
    # them, a role's own head moves that role, and agent, model and key go in
    # one write. The keys are made up and really saved; what no gate has, a
    # sandbox host and an answer from a model's maker, is stood in.
    claude, openai = "sk-ant-gate-picker-0123456789", "sk-proj-gate-picker-0123454321"
    api(page, "SaveProviderKey", {"provider": "anthropic", "api_key": claude})
    world = stand_in_agents(page, key_last=None)
    sent: list[dict] = []
    page.on("request", lambda r: sent.append(r.post_data_json["fields"]) if r.url.endswith("/UseAgent") else None)
    made = role_agents(page)[0]
    skills = {a["id"]: a["prompt"] for a in made}
    bar = page.locator("[data-ai-state]")
    act = bar.get_by_role("button", name="Change agent", exact=True)

    def asks(shape: str = "dialog"):
        box = page.locator(f"[data-choose={shape}]")
        expect(box.get_by_role("heading", name="Choose a coding agent", exact=True)).to_be_visible()
        return box

    step("ai: Change agent lists the agents that run, Claude and Codex, each with how its key stands")
    page.goto(f"{BASE}/ai")
    expect(bar).to_have_attribute("data-ai-state", "on")
    act.click()
    box = asks()
    expect(box.get_by_role("radio")).to_have_count(2)
    expect(box.locator("[data-runner=claude]")).to_contain_text("Key ends in 6789")
    expect(box.locator("[data-runner=codex]")).to_contain_text("Needs a key")
    expect(box.locator("[data-runner=claude]")).to_contain_text("Anthropic · Asks before it acts")
    expect(box.locator("[data-runner=codex]")).to_contain_text("OpenAI · Does not ask")
    expect(box.get_by_role("radio", name=re.compile("^Claude"))).to_be_checked()
    expect(box.get_by_text("Use it for", exact=True)).to_have_count(0)
    page.keyboard.press("Escape")
    expect(box).to_have_count(0)
    expect(act).to_be_focused()

    step("ai: Codex asks for an OpenAI key, says what will happen, and saves nothing without one")
    page.keyboard.press("Enter")
    box.get_by_role("radio", name=re.compile("^Claude")).focus()
    page.keyboard.press("ArrowDown")
    expect(box.get_by_role("radio", name=re.compile("^Codex"))).to_be_checked()
    field = box.get_by_label("OpenAI API key", exact=True)
    expect(field).to_have_attribute("type", "password")
    expect(box.get_by_label("Model", exact=True)).to_have_text("Its default model")
    expect(box.locator("[data-choose-says]")).to_have_text(
        "All four roles will run on Codex. Your skill files stay as they are. The chat stays on Claude, on your Anthropic key.")
    use = box.get_by_role("button", name="Use Codex", exact=True)
    use.click(force=True)
    expect(field).to_be_focused()
    assert sent == [], f"a choice with no key was sent: {len(sent)}"
    field.fill("short")
    use.click()
    expect(box.get_by_role("alert")).to_contain_text("does not look like an API key")
    assert {a["runner"] for a in role_agents(page)[0]} == {"claude"}, "a refused choice moved a role"

    step("ai: one press moves every role to Codex, with its key and model, and keeps their skill files")
    sent.clear()
    box.get_by_label("Model", exact=True).click()
    expect(page.get_by_role("option")).to_have_text(["Its default model", "GPT-6 Luna", "GPT-6.2 Sol", "GPT-6.3 Astra"])
    page.get_by_role("option", name="GPT-6 Luna", exact=True).click()
    field.fill(openai)
    field.press("Enter")
    expect(page.get_by_text("Your agents run on Codex", exact=True).first).to_be_visible()
    expect(box).to_have_count(0)
    assert sent == [{"runner": "codex", "model": "openai:gpt-6-luna", "api_key": openai, "agent_id": ""}], \
        f"the choice sent {[sorted(x) for x in sent]}"
    expect(bar.get_by_role("heading", name="Your agents run on Codex", exact=True)).to_be_visible()
    expect(bar.locator("[data-ai-fact=Model]")).to_contain_text("GPT-6 Luna")
    expect(bar.locator("[data-ai-fact='OpenAI key']")).to_contain_text("ends in 4321")
    expect(page.locator("#ai-act")).to_be_focused()
    now = role_agents(page)[0]
    assert {(a["runner"], a["model"]) for a in now} == {("codex", "openai:gpt-6-luna")}, now
    assert {a["id"]: a["prompt"] for a in now} == skills, "moving to Codex changed a skill file"
    assert openai not in page.content(), "the page still holds the key after it was saved"
    expect(page.locator("[data-role-agent]")).to_have_count(0)

    step("ai: one role goes back to Claude on the key that is there, and its row alone says so")
    agent = builder_agent(page)
    pane = skill_pane(page, agent)
    other = pane.get_by_role("button", name="Use another agent for this role", exact=True)
    other.click()
    box = asks()
    scope = box.get_by_role("group", name="Use it for", exact=True)
    expect(scope.get_by_role("button", name="Only this role", exact=True)).to_have_attribute("aria-pressed", "true")
    box.get_by_role("radio", name=re.compile("^Claude")).check()
    expect(box).to_contain_text("It runs on the Anthropic key you saved.")
    expect(box.locator("[data-choose-says]")).to_have_text(
        f"The {agent['name']} will run on Claude. Its skill file stays as it is.")
    sent.clear()
    box.get_by_role("button", name="Use Claude", exact=True).click()
    expect(box).to_have_count(0)
    expect(other).to_be_focused()
    assert [(x["runner"], x["api_key"], x["agent_id"]) for x in sent] == [("claude", "", agent["id"])], sent
    said = page.locator("[data-role-agent]")
    expect(said).to_have_count(1)
    expect(role_row(page, agent).locator("[data-role-agent=claude]")).to_have_text("Runs on Claude")
    expect(pane.get_by_label("Runs on Claude,", exact=True)).to_be_visible()
    expect(bar).to_contain_text("3 of 4 roles use it. The other has an agent of its own.")
    world["refused_at"] = "2026-12-21T08:00:00Z"
    page.reload()
    expect(bar).to_have_attribute("data-ai-state", "on")
    expect(role_row(page, agent).locator("[data-role-trouble]")).to_contain_text("Anthropic refused its key")
    world["refused_at"] = ""

    step("settings: both keys say what each one runs")
    window = agent_settings(page)
    expect(window.locator("[data-key-row=anthropic]")).to_contain_text("Runs one role and the chat. Remove the key to stop them.")
    expect(window.locator("[data-key-row=openai]")).to_contain_text("Runs three roles. Remove the key to stop them.")

    step("phone: the choice is a sheet from the bottom, every control 44 px, and All four agents moves them all")
    page.set_viewport_size({"width": 390, "height": 844})
    page.goto(f"{BASE}/ai")
    pane = skill_pane(page, agent)
    pane.get_by_role("button", name="Use another agent for this role", exact=True).click()
    box = asks("sheet")
    page.wait_for_timeout(400)
    at = box.bounding_box()
    assert at["x"] == 0 and at["width"] == 390 and round(at["y"] + at["height"]) == 844, f"the sheet is {at}"
    found = page.evaluate(SHORT_TARGETS, "[data-choose=sheet]")
    assert found["seen"] >= 8 and not found["short"], f"the sheet has controls under 44 px: {found}"
    assert page.evaluate(DASHED, "[data-choose=sheet]") == [], "the sheet draws a dashed edge"
    box.get_by_role("button", name="All four agents", exact=True).click()
    expect(box.locator("[data-choose-says]")).to_have_text(
        "All four roles will run on Claude. Your skill files stay as they are.")
    box.get_by_role("button", name="Use Claude", exact=True).click()
    expect(box).to_have_count(0)
    wide = page.evaluate("document.documentElement.scrollWidth")
    assert wide <= 390, f"the Agents page is {wide} px wide on a phone"
    page.set_viewport_size({"width": 1280, "height": 900})
    expect(bar.get_by_role("heading", name="Your agents run on Claude", exact=True)).to_be_visible()
    now = role_agents(page)[0]
    assert {a["runner"] for a in now} == {"claude"} and {a["id"]: a["prompt"] for a in now} == skills, now

    step("chat: with no Anthropic key a new chat says that it runs on Claude, and its button opens the key")
    api(page, "UseAgent", {"runner": "claude", "model": "anthropic:claude-sonnet-5-5"})
    for maker in ("anthropic", "openai"):
        api(page, "RemoveProviderKey", {"provider": maker})

    def keyless(route) -> None:
        real = route.fetch()
        data = real.json()
        view = first_report(data)
        view.get("workspace", view)["chat_needs_key"] = True
        route.fulfill(response=real, json=data)

    page.route("**/GetWorkspace", keyless)
    page.goto(f"{BASE}/overview")
    settle(page, "/overview", "Overview")
    page.locator("[data-chat-launcher]").filter(visible=True).click()
    note = page.locator("[data-chat-key-note]")
    expect(note).to_contain_text("The chat runs on Claude, whichever agent your roles use, so it needs an Anthropic key.")
    expect(page.locator("[data-chat-suggest]").first).to_be_hidden()
    note.get_by_role("button", name="Add an Anthropic key", exact=True).click()
    page.wait_for_url(re.compile(r"/ai\?tab=settings"))
    row = page.locator("[data-agent-settings] [data-key-row=anthropic]")
    expect(row.get_by_label("Anthropic API key", exact=True)).to_be_visible()
    expect(page.locator("[data-settings=window]")).to_have_count(0)
    # On the Agents page itself the button asks the page, which opens the field again.
    row.get_by_role("button", name="Close", exact=True).click()
    expect(row.get_by_label("Anthropic API key", exact=True)).to_have_count(0)
    page.get_by_role("tab", name="Agents", exact=True).click()
    note.get_by_role("button", name="Add an Anthropic key", exact=True).click()
    expect(row.get_by_label("Anthropic API key", exact=True)).to_be_visible()
    expect(page.get_by_role("tab", name="Settings", exact=True)).to_have_attribute("aria-selected", "true")
    page.locator("[data-chat-launcher]").filter(visible=True).click()
    page.unroute_all(behavior="wait")


def main_repo_once(page) -> None:
    # #222: a task made in Flowline names no repository, so a project with two
    # or more says which one its agents read.
    step("settings: a project with two repositories names its main one, and keeps it")
    pid = api(page, "ListProjects", {})[0]["__jid"]
    api(page, "AddRepo", {"full_name": "ci-org/main-a", "project_id": pid})

    def dialog():
        shown = project_tab(page, pid).locator("[data-settings-group=repos]")
        expect(shown.locator("[data-project-repo='ci-org/main-a']")).to_be_visible()
        return shown

    several = [r["full_name"] for r in api(page, "ListRepos", {}) if r["project_id"] == pid]
    if several == ["ci-org/main-a"]:
        expect(dialog().get_by_role("button", name=re.compile("^(Make main|Main): "))).to_have_count(0)
    api(page, "AddRepo", {"full_name": "ci-org/main-b", "project_id": pid})
    shown = dialog()
    expect(shown.get_by_role("button", name=re.compile("^Main: "))).to_have_count(0)
    pick = shown.get_by_role("button", name="Make main: ci-org/main-b", exact=True)
    with page.expect_response("**/SetMainRepo"):
        pick.click()
    chosen = shown.get_by_role("button", name="Main: ci-org/main-b", exact=True)
    expect(chosen).to_be_visible()
    expect(chosen).to_be_focused()
    shown = dialog()
    expect(shown.get_by_role("button", name="Main: ci-org/main-b", exact=True)).to_be_visible()
    expect(shown.get_by_role("button", name=re.compile("^Main: "))).to_have_count(1)
    for repo in api(page, "ListRepos", {}):
        if repo["full_name"].startswith("ci-org/main-"):
            api(page, "RemoveRepo", {"repo_id": repo["id"]})


def on_its_own_once(page) -> None:
    # #276: a project's tasks flow on their own only once a person turns it on,
    # on the project's Settings tab, saved the moment it is flipped.
    step("project: Runs on its own starts off on the Settings tab, saves at once, says it merges, and stays")
    pid = api(page, "ListProjects", {})[0]["__jid"]

    def group():
        return project_tab(page, pid).locator("[data-settings-group=agents]")

    shown = group()
    expect(shown.locator("[data-on-its-own=off]")).to_be_visible()
    expect(shown).to_contain_text("An approved change merges to the base branch: for test repositories.")
    with page.expect_response("**/SetOnItsOwn"):
        shown.get_by_role("switch", name="Runs on its own").click()
    expect(shown.locator("[data-on-its-own=on]")).to_be_visible()
    expect(group().locator("[data-on-its-own=on]")).to_be_visible()
    assert next(p for p in api(page, "ListProjects", {}) if p["__jid"] == pid)["on_its_own"] is True
    api(page, "SetOnItsOwn", {"project_id": pid, "on_its_own": False})


def agents_elsewhere_once(page) -> None:
    # #196: the agents show where their work does. The Workspace page's roles
    # each name their agent, and the Overview counts the week's runs by agent,
    # only while there are some (CI runs none, so the counts are stood in).
    step("settings: each role that owns a step names its agent, and the name opens Agents and closes Settings")
    agents, owners = role_agents(page)
    window = settings_at(page, "roles")
    cells = window.locator("#section-roles [data-role-agent]")
    expect(cells.get_by_role("link", name="Not started", exact=True)).to_have_count(len(owners))
    cells.get_by_role("link", name="Not started", exact=True).first.click()
    settle(page, "/ai\\?tab=agents", "Agents")
    expect(page.locator("[data-settings=window]")).to_have_count(0)
    expect(page.locator("[data-agent-row]")).to_have_count(len(owners))

    step("overview: the week's agent runs, by agent, only while there are some")
    with page.expect_response("**/ListAgents"):
        page.goto(f"{BASE}/overview")
    settle(page, "/overview", "Overview")
    expect(page.locator("[data-agents-week]")).to_have_count(0)
    busy = agents[0]["id"]

    def a_busy_week(route) -> None:
        real = route.fetch()
        data = real.json()
        fields = data["data"].get("fields") or {}
        for a in (fields if "reports" in fields else data["data"])["reports"][0]:
            if a.get("id") == busy:
                a.update({"week_runs": 3, "week_done": 2, "week_cancelled": 1, "week_tokens": 12400})
        route.fulfill(response=real, json=data)

    page.route("**/ListAgents", a_busy_week)
    page.reload()
    table = page.locator("[data-agents-week]")
    expect(table.locator("tbody tr")).to_have_count(1)
    expect(table.locator("tbody tr td")).to_have_text([agents[0]["name"], "3", "2", "1", "12k"])
    page.unroute_all(behavior="wait")




def mcp_ping(page, token: str) -> int:
    # One MCP call with the token the page showed, in the older protocol shape.
    answer = page.request.post(f"{BASE}/mcp", data=json.dumps({"jsonrpc": "2.0", "id": 1, "method": "ping"}),
                               headers={"Content-Type": "application/json", "Authorization": f"Bearer {token}"})
    return answer.status


def mcp_token_once(page) -> None:
    # Settings › MCP: a token is shown once, works as the bearer token of
    # /mcp, reads back as a row without its value, and stops working the
    # moment it is revoked.
    step("mcp: a new token is shown once and answers at /mcp")
    settings_at(page, "mcp")
    expect(page.get_by_text("No tokens yet.", exact=False)).to_be_visible()
    page.get_by_role("button", name="New token", exact=True).click()
    dialog = page.locator("[role=dialog][data-state=open]:not([data-settings])")
    expect(dialog.get_by_role("button", name="Create token", exact=True)).to_be_disabled()
    dialog.get_by_label("Name").fill("CI client")
    dialog.get_by_role("button", name="Read and write", exact=True).click()
    dialog.get_by_role("button", name="Create token", exact=True).click()
    expect(dialog.get_by_text("Copy your token", exact=True)).to_be_visible()
    token = dialog.locator("code").first.inner_text()
    assert token.startswith("flw_") and len(token) > 40, f"the token shown is {token[:8]}..."
    assert mcp_ping(page, token) == 200, "the token the page showed is refused at /mcp"
    dialog.get_by_role("button", name="Done", exact=True).click()
    expect(dialog).to_be_hidden()

    step("mcp: the row reads back without the token, and Revoke ends it")
    page.reload()
    expect(page.locator("[data-settings-pane=mcp]")).to_be_visible()
    row = page.get_by_role("list", name="Access tokens").get_by_role("listitem")
    expect(row).to_have_count(1)
    expect(row.get_by_text("CI client", exact=True)).to_be_visible()
    expect(row.get_by_text("Read and write", exact=True)).to_be_visible()
    expect(row.get_by_text(f"Ends in {token[-4:]}", exact=False)).to_be_visible()
    assert token not in page.content(), "the page still holds the token after a reload"
    row.get_by_role("button", name="Revoke", exact=True).click()
    dialog = page.locator("[role=alertdialog][data-state=open], [role=dialog][data-state=open]:not([data-settings])")
    expect(dialog.get_by_text("Revoke CI client?", exact=True)).to_be_visible()
    dialog.get_by_role("button", name="Revoke token", exact=True).click()
    expect(page.get_by_text("No tokens yet.", exact=False)).to_be_visible()
    assert mcp_ping(page, token) == 401, "a revoked token still answers at /mcp"


DASHED = """sel => [...(document.querySelector(sel) || document.body).querySelectorAll('*')]
    .filter(e => e.checkVisibility() && !e.matches('.ai-mark') && ['Top', 'Right', 'Bottom', 'Left'].some(side => {
        const c = getComputedStyle(e);
        return c['border' + side + 'Style'] == 'dashed' && parseFloat(c['border' + side + 'Width']) > 0;
    }))
    .map(e => (e.innerText || e.getAttribute('aria-label') || '').trim().replace(/\\s+/g, ' ').slice(0, 40))"""


def dashed_edges_once(page) -> None:
    # #90: a dashed edge is AI's own. A server that cannot store keys, a
    # missing key, a task's empty field and a role with no AI drew one too.
    # Only the reply that says whether keys can be stored is stood in.
    step("ai: a server that cannot store keys says so in a solid note, and a missing key is a solid chip")

    def no_store(route) -> None:
        real = route.fetch()
        answer = real.json()
        data = answer["data"]
        (data["fields"].get("reports") or data["reports"])[0]["secrets_ready"] = False
        route.fulfill(response=real, json=answer)

    page.route("**/ListAiKeys", no_store)
    window = agent_settings(page)
    expect(window.get_by_text("This server cannot store keys yet", exact=False)).to_be_visible()
    expect(window.get_by_text("No key", exact=True).first).to_be_visible()
    found = page.evaluate(DASHED, "[data-agent-settings]")
    assert found == [], f"the Agents page's Settings draws a dashed edge on what is not AI's: {found}"
    page.unroute("**/ListAiKeys")

    step("board: a new task's fields are solid chips, with no dashed edge")
    page.goto(f"{BASE}/board?new=1")
    dialog = page.locator("[role=dialog][data-state=open]")
    expect(dialog.get_by_role("button", name="More", exact=True)).to_be_visible()
    found = page.evaluate(DASHED, "[role=dialog][data-state=open]")
    assert found == [], f"the new task dialog's dashed edges are {found}"
    page.keyboard.press("Escape")
    expect(dialog).to_be_hidden()

    step("board: a task's empty fields are quiet buttons with no edge")
    held = (api(page, "ListTasks", {"scope": "all"}).get("rows") or [{}])[0]
    page.goto(f"{BASE}/board?task={held['id']}")
    sheet = page.locator("[data-task-sheet]")
    expect(sheet.get_by_role("button", name="Tags", exact=True)).to_be_visible()
    found = page.evaluate(DASHED, "[data-task-sheet]")
    assert found == [], f"the task sheet draws a dashed edge on what is not AI's: {found}"
    page.keyboard.press("Escape")
    expect(sheet).to_be_hidden()


def read_cache_once(page) -> None:
    # The layout reads the account once and keeps it, and the board's snapshot
    # primes the app's workspace cache (lib/workspace).
    step("cache: the board opens")
    hits: list[str] = []
    page.on("request", lambda r: hits.append(r.url)
            if called(r.url, "GetWorkspace") or r.url.endswith("/__jac/auth/me") else None)
    page.goto(f"{BASE}/board")
    settle(page, "/board", "Board")

    # The board's snapshot primes the app's workspace cache (lib/workspace),
    # so the pages after it mount on it without a request.
    step("cache: board, flow line, roadmap, board make no GetWorkspace and one account read")
    page.get_by_role("link", name="Flow line", exact=True).click()
    settle(page, "/flowlines", "Flow line")
    page.get_by_role("link", name="Roadmap", exact=True).click()
    roadmap_open(page)
    page.get_by_role("link", name="Board", exact=True).click()
    settle(page, "/board", "Board")
    page.wait_for_timeout(1500)
    workspace = [u for u in hits if called(u, "GetWorkspace")]
    me = [u for u in hits if u.endswith("/__jac/auth/me")]
    assert not workspace, f"GetWorkspace was requested {len(workspace)} times, expected none"
    assert len(me) == 1, f"the account was read {len(me)} times, expected 1"

    # Settings reads the cached workspace and its sections render from it, so
    # a jump between sections makes no request (issue #228).
    step("cache: jumping between the Settings window's sections makes no request")
    calls: list[str] = []
    page.on("request", lambda r: calls.append(r.url) if "/__jac/" in r.url else None)
    page.locator("aside[aria-label=Navigation] [data-settings-open]").click()
    window = page.locator("[data-settings=window]")
    expect(window.get_by_role("heading", name="General", exact=True)).to_be_visible()
    page.wait_for_timeout(1000)
    del calls[:]
    for key, marker in (("projects", "New project"), ("roles", "Set by Flowline"),
                        ("appearance", "Kept in this browser only."), ("general", "The name this workspace goes by.")):
        window.locator(f"[data-settings-item={key}]").click()
        expect(window.locator(f"[data-settings-pane={key}]").get_by_text(marker, exact=True).first).to_be_visible()
    page.wait_for_timeout(1000)
    assert not calls, f"section switches made {len(calls)} requests: {calls}"

    # A roster write drops the cache: the tab's own refetch is the one
    # request, and the overview then mounts on it.
    step("cache: a project saved on its Settings tab then the overview makes exactly one GetWorkspace")
    window.locator("[data-settings-item=projects]").click()
    window.get_by_role("button", name="Open CI Project's settings", exact=True).click()
    expect(window).to_have_count(0)
    basics = page.locator("[data-project-settings] [data-settings-group=project]")
    expect(basics).to_contain_text("CI Project")
    page.wait_for_timeout(1000)
    del hits[:]
    basics.get_by_role("button", name="Rename", exact=True).click()
    dialog = page.locator("[role=dialog][data-state=open]:not([data-settings])")
    expect(dialog.get_by_role("heading", name="Edit project", exact=True)).to_be_visible()
    dialog.locator("textarea").fill("Kept by the cache probe.")
    with page.expect_response("**/SaveProject"):
        dialog.get_by_role("button", name="Save", exact=True).click()
    expect(dialog).to_have_count(0)
    expect(basics).to_contain_text("Kept by the cache probe.")
    page.get_by_role("link", name="Overview", exact=True).click()
    expect(page.get_by_role("heading", name="Overview", exact=True)).to_be_visible()
    page.wait_for_timeout(1500)
    workspace = [u for u in hits if called(u, "GetWorkspace")]
    assert len(workspace) == 1, f"GetWorkspace was requested {len(workspace)} times after the save, expected 1"
    assert not [u for u in hits if u.endswith("/__jac/auth/me")], "the account was read again after the first load"


CARDS = """sel => {
    const probe = document.createElement('div'); document.body.append(probe);
    const read = v => { probe.style.backgroundColor = `var(${v})`; return getComputedStyle(probe).backgroundColor; };
    const card = read('--bg-elevated'), well = read('--bg-surface'); probe.remove();
    const CARD = '.surface, [data-slot="card"], [data-slot="dialog-content"]';
    const root = sel ? document.querySelector(sel) : document;
    const drawn = [...(root.matches && root.matches(CARD) ? [root] : []), ...root.querySelectorAll(CARD)]
        .filter(e => e.getClientRects().length > 0);
    return {card, well, cards: drawn.length, fills: [...new Set(drawn.map(e => getComputedStyle(e).backgroundColor))]};
}"""


def card_surfaces_once(page) -> None:
    # #89: a card was the grey of a well on the Workspace, Overview and Setup
    # pages and white on the AI page. A card with no fill sits inside a card.
    step("surfaces: a card is the raised surface in Settings, on the Overview and Agents pages, a dialog too, in both themes")

    def judge(where: str, own: bool, root: str | None = None) -> None:
        for theme in ("light", "dark"):
            page.emulate_media(color_scheme=theme)
            page.wait_for_timeout(250)
            got = page.evaluate(CARDS, root)
            assert got["card"] != got["well"], f"the card and the well are one colour: {got}"
            grey = [f for f in got["fills"] if f == got["well"]]
            assert not grey, f"{where}, {theme}: a card is the well's grey {got['well']}, not the card's {got['card']}: {got}"
            if own:
                odd = [f for f in got["fills"] if f not in (got["card"], "rgba(0, 0, 0, 0)")]
                assert got["cards"] > 0 and not odd, f"{where}, {theme}: a card is not the card surface {got['card']}: {got}"
        page.emulate_media(color_scheme="light")

    window = settings_at(page, "projects")
    expect(window.locator(".surface").first).to_be_visible()
    judge("Settings › Projects", True, "[data-settings=window]")
    window.get_by_role("button", name="New project").first.click()
    made = page.locator('[data-slot="dialog-content"]:not([data-settings])')
    expect(made).to_be_visible()
    judge("the New project dialog", True, '[data-slot="dialog-content"]:not([data-settings])')
    close_over_settings(page)
    page.keyboard.press("Escape")
    expect(window).to_have_count(0)
    page.goto(f"{BASE}/overview")
    settle(page, "/overview", "Overview")
    page.wait_for_timeout(800)
    judge("the Overview", False)
    window = agent_settings(page)
    expect(window.get_by_text("Anthropic key", exact=True)).to_be_visible()
    judge("the Agents page's Settings", True, "[data-agent-settings]")
    project_tab(page, api(page, "ListProjects", {})[0]["__jid"])
    judge("a project's Settings tab", True, "[data-project-settings]")
    page.goto(f"{BASE}/ai")
    settle(page, "/ai", "Agents")
    expect(page.locator("[data-ai-state]")).to_be_visible()
    judge("the Agents page", False)
    page.emulate_media(color_scheme="null")


def page_scroll_once(page) -> None:
    # A page change opens at the top rather than keeping the last page's scroll;
    # a link to a section on the new page opens that section, and only it. The
    # window is short, so the Overview scrolls with no setup checklist on it.
    was = page.viewport_size
    page.set_viewport_size({"width": 1280, "height": 560})

    def scrolled_overview() -> None:
        page.goto(f"{BASE}/overview")
        settle(page, "/overview", "Overview")
        page.evaluate("window.scrollTo({top: 400, behavior: 'instant'})")
        page.wait_for_function("window.scrollY > 100")

    step("scroll: a new page opens at its top")
    scrolled_overview()
    page.get_by_role("link", name=re.compile(r"^Agents"), exact=False).filter(visible=True).first.click()
    expect(page.get_by_role("heading", name="Agents", exact=True).filter(visible=True).first).to_be_visible()
    page.wait_for_timeout(400)
    assert page.evaluate("window.scrollY") == 0, "the new page kept the last page's scroll"

    # #291 item 9: the sidebar's plus opens the New project dialog over the page,
    # with no Settings window under it, and leaves the page where it was;
    # Settings › Projects opens the same dialog over the window.
    step("settings: the sidebar's plus opens New project over the page alone, and Settings › Projects the same dialog")
    scrolled_overview()
    held = page.evaluate("window.scrollY")
    page.get_by_role("button", name="New project", exact=True).filter(visible=True).first.click()
    dialog = page.locator("[role=dialog][data-state=open]:not([data-settings])")
    expect(dialog.get_by_role("heading", name="New project", exact=True)).to_be_visible()
    expect(page.locator("[data-settings=window]")).to_have_count(0)
    assert "new=" not in page.evaluate("window.location.search"), "the ask went into the address"
    assert page.evaluate("window.location.pathname") == "/overview", "New project left the page"
    page.keyboard.press("Escape")
    expect(dialog).to_have_count(0)
    assert page.evaluate("window.scrollY") == held, "the page under New project lost its scroll"
    page.keyboard.press("ControlOrMeta+,")
    window = page.locator("[data-settings=window]")
    window.locator("[data-settings-item=projects]").click()
    page.wait_for_function(
        "document.querySelector('[data-settings=window] #section-projects')"
        " && !document.getElementById('section-roles')"
    )
    window.get_by_role("button", name="New project", exact=True).click()
    expect(dialog.get_by_role("heading", name="New project", exact=True)).to_be_visible()
    on_top(page, "New project")
    close_over_settings(page)
    expect(window).to_be_visible()
    page.keyboard.press("Escape")
    expect(window).to_have_count(0)
    assert page.evaluate("window.scrollY") == held, "the page under Settings lost its scroll"
    page.set_viewport_size(was)


# Every size text is drawn at, with one example each: HTML only (a chart's SVG
# labels scale with their drawing), and only what a reader can see.
TYPE_SIZES = """() => {
    const seen = {}, walker = document.createTreeWalker(document.body, NodeFilter.SHOW_TEXT);
    const shown = (el) => {
        const box = el.getBoundingClientRect();
        if (box.width < 1 || box.height < 1) return false;
        for (let e = el; e; e = e.parentElement) {
            const cs = getComputedStyle(e);
            if (cs.display === 'none' || cs.visibility !== 'visible' || cs.opacity === '0') return false;
        }
        return true;
    };
    while (walker.nextNode()) {
        const text = walker.currentNode.nodeValue.trim(), el = walker.currentNode.parentElement;
        if (!text || !el || el.closest('svg, script, style, noscript') || !shown(el)) continue;
        const size = getComputedStyle(el).fontSize;
        if (!(size in seen)) seen[size] = el.tagName.toLowerCase() + ' "' + text.slice(0, 30) + '"';
    }
    return seen;
}"""


def type_scale_once(page) -> None:
    # Issue #86: text was drawn at 12, 12.5, 12.8, 13, 13.5 and 14 px side by
    # side. Six sizes now, by role; 34 px and up is for the pages a visitor sees,
    # 34 for the Overview's figures (R17), and below lg for a page's h1, its large
    # title (R6).
    step("type: every page draws its text at 12, 13, 15, 17 or 22 px, the Overview's figures, a phone's page titles and a visitor's pages at 34 too")
    scale = {"12px", "13px", "15px", "17px", "22px"}
    off: dict[str, dict] = {}
    seen: set[str] = set()

    def measure(where: str, on, display: bool = False, figures: bool = False) -> None:
        on.wait_for_timeout(400)
        found = on.evaluate(TYPE_SIZES)
        assert found, f"no text was found on {where}"
        seen.update(found)
        wrong = {size: eg for size, eg in found.items()
                 if size not in scale and not (display and float(size[:-2]) >= 34)
                 and not (figures and size == "34px")
                 and not (width < 1024 and size == "34px" and eg.startswith("h1 "))}
        if wrong:
            off[where] = wrong

    def opened(path: str) -> None:
        page.goto(f"{BASE}{path}")
        expect(page.get_by_role("navigation", name="Pages", exact=True).filter(visible=True).first).to_be_visible()
        expect(page.locator("main [aria-busy=true]")).to_have_count(0)
        if path in SHOWN:
            expect(page.locator(SHOWN[path]).first).to_be_visible()

    for width in (1280, 390):
        page.set_viewport_size({"width": width, "height": 900})
        opened("/board")
        expect(page.locator("[data-task-row]").first).to_be_visible()
        measure(f"/board at {width}", page)
        page.locator("[data-task-open]").first.click()
        expect(page.locator("[role=dialog][data-state=open]").get_by_role("button", name="Close", exact=True)).to_be_visible()
        measure(f"the task sheet at {width}", page)
        for path in ("/flowlines", "/roadmap", "/overview", "/ai?tab=activity", "/ai?tab=agents", *SHOWN):
            opened(path)
            measure(f"{path} at {width}", page, figures=path == "/overview")
        for key in SETTINGS_KEYS:
            # The window opens over the Overview, whose figures are 34 px (R17).
            settings_at(page, key)
            measure(f"Settings › {key} at {width}", page, figures=True)
        visitor = page.context.browser.new_context(viewport={"width": width, "height": 900})
        out = visitor.new_page()
        for path in ("/", "/login", "/login?mode=signup"):
            out.goto(f"{BASE}{path}")
            expect(out.get_by_role("heading").first).to_be_visible()
            measure(f"{path} as a visitor at {width}", out, display=True)
        visitor.close()
    page.set_viewport_size({"width": 1280, "height": 900})
    assert not off, f"text is drawn off the type scale: {json.dumps(off)[:1500]}"
    missing = scale - seen
    assert not missing, f"no page drew text at {sorted(missing)}, so the walk read too little"


CONTROL_HEIGHTS = """() => {
    const alpha = (c) => {
        if (c === 'transparent') return 0;
        const slash = c.match(/\\/\\s*([\\d.]+%?)\\s*\\)$/);
        if (slash) return slash[1].endsWith('%') ? parseFloat(slash[1]) / 100 : parseFloat(slash[1]);
        const parts = c.match(/^rgba\\(([^)]+)\\)$/);
        return parts ? parseFloat(parts[1].split(',')[3]) : 1;
    };
    const shown = (el) => {
        const box = el.getBoundingClientRect();
        if (box.width < 1 || box.height < 1) return false;
        for (let e = el; e; e = e.parentElement) {
            const cs = getComputedStyle(e);
            if (cs.display === 'none' || cs.visibility !== 'visible' || cs.opacity === '0') return false;
        }
        return true;
    };
    const stacked = (el) => {
        const tops = [], walker = document.createTreeWalker(el, NodeFilter.SHOW_TEXT), range = document.createRange();
        while (walker.nextNode()) {
            if (!walker.currentNode.nodeValue.trim()) continue;
            range.selectNodeContents(walker.currentNode);
            for (const r of range.getClientRects()) if (r.width > 0) tops.push(r.top);
        }
        return tops.length > 1 && Math.max(...tops) - Math.min(...tops) > 10;
    };
    const found = {}, done = new Set();
    for (const el of document.querySelectorAll('button, a[href], input, select, summary, [role=combobox], [role=tab]')) {
        if (el.matches('[type=checkbox], [type=radio], [type=hidden], [type=file], [role=switch], [role=checkbox], [role=option], [role^=menuitem]')) continue;
        if (el.closest('svg, [aria-hidden=true], [inert], [data-canvas=flow], [data-sonner-toaster]') || !shown(el)) continue;
        const group = el.matches('[aria-pressed], [role=tab]') ? el.closest('[role=group], [role=tablist]') : null, box = group || el;
        if (done.has(box)) continue;
        done.add(box);
        const cs = getComputedStyle(box);
        const edge = parseFloat(cs.borderTopWidth) > 0 && cs.borderTopStyle !== 'none' && alpha(cs.borderTopColor) > 0.02;
        const ring = /0px 0px 0px 1px/.test(cs.boxShadow);
        if ((!edge && !ring && alpha(cs.backgroundColor) <= 0.02) || stacked(box)) continue;
        const height = Math.round(box.getBoundingClientRect().height * 10) / 10;
        const name = (el.getAttribute('aria-label') || (group && group.getAttribute('aria-label')) || el.innerText || el.placeholder || el.tagName).trim().replace(/\\s+/g, ' ').slice(0, 28);
        (found[height] = found[height] || []).push(el.tagName.toLowerCase() + ' "' + name + '"');
    }
    return found;
}"""


def control_heights_once(page) -> None:
    # Issue #88: controls were 24, 26, 28, 30, 32, 36, 40, 44 and 48 px tall.
    # Three heights now. A control is what draws its own box at rest: a
    # segmented control (pressed buttons or tabs) is its track, and a card of
    # two lines is not one.
    step("controls: from lg up every control that draws a box is 28, 32 or 40 px tall")
    scale = {28.0, 32.0, 40.0}
    off: dict[str, dict] = {}
    seen: set[float] = set()

    def measure(where: str, on) -> None:
        on.wait_for_timeout(400)
        found = on.evaluate(CONTROL_HEIGHTS)
        assert found, f"no control that draws a box was found on {where}"
        seen.update(float(height) for height in found)
        wrong = {height: names[:4] for height, names in found.items() if float(height) not in scale}
        if wrong:
            off[where] = wrong

    def opened(path: str) -> None:
        page.goto(f"{BASE}{path}")
        expect(page.get_by_role("navigation", name="Pages", exact=True).filter(visible=True).first).to_be_visible()
        expect(page.locator("main [aria-busy=true]")).to_have_count(0)
        if path in SHOWN:
            expect(page.locator(SHOWN[path]).first).to_be_visible()

    page.set_viewport_size({"width": 1280, "height": 900})
    opened("/board")
    expect(page.locator("[data-task-row]").first).to_be_visible()
    measure("/board", page)
    page.locator("[data-task-open]").first.click()
    expect(page.locator("[role=dialog][data-state=open]").get_by_role("button", name="Close", exact=True)).to_be_visible()
    measure("the task sheet", page)
    opened("/board?new=1")
    expect(page.get_by_role("dialog").get_by_role("button", name="Create task", exact=True)).to_be_visible()
    measure("the new task dialog", page)
    opened("/board")
    page.locator("[data-chat-launcher]").click()
    expect(page.locator("[data-chat-input]")).to_be_visible()
    measure("the chat", page)
    page.get_by_role("button", name="Close the chat", exact=True).click()
    opened("/flowlines")
    measure("/flowlines", page)
    for path in ("/roadmap", "/overview", "/ai?tab=activity", "/ai?tab=agents", *SHOWN):
        opened(path)
        measure(path, page)
    for key in SETTINGS_KEYS:
        settings_at(page, key)
        measure(f"Settings › {key}", page)
    opened("/overview")
    trigger = page.locator("aside[aria-label=Navigation] button[aria-label^='Workspace menu']")
    trigger.click()
    expect(page.get_by_role("menuitem", name=re.compile("^Settings")).first).to_be_visible()
    tall = trigger.bounding_box()["height"]
    assert tall == 32, f"the workspace menu's trigger draws a {tall} px box while open"
    page.keyboard.press("Escape")
    visitor = page.context.browser.new_context(viewport={"width": 1280, "height": 900})
    out = visitor.new_page()
    for path in ("/", "/login", "/login?mode=signup"):
        out.goto(f"{BASE}{path}")
        expect(out.get_by_role("heading").first).to_be_visible()
        measure(f"{path} as a visitor", out)
    visitor.close()
    assert not off, f"a control is off the three heights: {json.dumps(off)[:1500]}"
    missing = scale - seen
    assert not missing, f"no page drew a control at {sorted(missing)} px, so the walk read too little"


def workspace_sections_once(page) -> None:
    # #81: a section's title dropped as the rail beside it grew. In the Settings
    # window (R13) the window keeps one size, the title one line and the nav
    # its place in every section, and a group's Add button is its last row.
    step("settings: ⌘, opens the window, whose nav, title and size hold still across sections")
    page.goto(f"{BASE}/overview")
    settle(page, "/overview", "Overview")
    gear = page.locator("aside[aria-label=Navigation] [data-settings-open]")
    expect(gear).to_have_attribute("aria-expanded", "false")
    page.keyboard.press("ControlOrMeta+,")
    window = page.locator("[data-settings=window]")
    expect(window.get_by_role("heading", name="General", exact=True)).to_be_visible()
    expect(gear).to_have_attribute("aria-expanded", "true")
    assert page.evaluate("window.location.pathname") == "/overview", "⌘, left the page"
    expect(window.locator("[data-settings-item]")).to_have_count(7)
    seen = {}
    for key in ("general", "projects", "roles", "github", "mcp", "appearance", "account"):
        item = window.locator(f"[data-settings-item={key}]")
        item.click()
        expect(item).to_have_attribute("aria-current", "page")
        page.wait_for_function("k => document.querySelector(`[data-settings-pane=${k}] #section-${k}`)", arg=key)
        page.wait_for_timeout(300)
        seen[key] = page.evaluate("""k => {
            const top = e => Math.round(e.getBoundingClientRect().top);
            const win = document.querySelector('[data-settings=window]'), box = win.getBoundingClientRect();
            const part = document.getElementById('section-' + k), group = part.lastElementChild;
            const add = group.lastElementChild && group.lastElementChild.querySelector(':scope > button');
            const help = part.querySelector(':scope > div:first-child p'), probe = document.createElement('span');
            probe.style.cssText = 'position:absolute;white-space:nowrap;visibility:hidden';
            probe.className = help ? help.className : ''; probe.textContent = help ? help.textContent : '';
            part.appendChild(probe); const need = probe.getBoundingClientRect().width; probe.remove();
            return {size: `${Math.round(box.width)}x${Math.round(box.height)}`, window: top(win),
                    room: help ? Math.round(help.getBoundingClientRect().width) : 0, need: Math.round(need),
                    link: top(win.querySelector('[data-settings-item]')), title: top(part.querySelector('h2')),
                    group: top(part.querySelector('.surface')),
                    help: part.querySelectorAll(':scope > div:first-child p').length,
                    last: add ? add.textContent.trim() : ''};
        }""", key)
    for what, said in (("size", "the window's size"), ("window", "the window"), ("link", "the nav's first item"),
                       ("title", "a section's title"), ("group", "a section's first group")):
        tops = {key: at[what] for key, at in seen.items()}
        assert len(set(tops.values())) == 1, f"{said} moves between sections: {tops}"
    bare = [key for key, at in seen.items() if at["help"] != 1]
    assert not bare, f"no single line of help above the group in {bare}"
    # Linux draws text a little wider: Roles' help fit by 1.4 px on a Mac and wrapped on CI.
    tight = {key: f"{at['need']} of {at['room']} px" for key, at in seen.items() if at["need"] > at["room"] * 0.95}
    assert not tight, f"a section's help line has under 5% to spare, so another engine can wrap it: {tight}"
    adds = {key: seen[key]["last"] for key in ("projects", "roles", "mcp")}
    # The roles are Flowline's (#193), so their group ends with a role, not an Add row.
    assert adds == {"projects": "New project", "roles": "", "mcp": "New token"}, \
        f"the last row of a group is not its Add button: {adds}"
    page.keyboard.press("Escape")
    expect(window).to_have_count(0)

    step("settings: a plain link to an old Settings address opens the window there, and the page stays")
    # The roadmap's empty state, the Overview's checklist and a lane's role still
    # link /workspace?tab=...; a click opens the window over the page it is on.
    page.evaluate("""() => { const a = document.createElement('a'); a.href = '/workspace?tab=mcp';
        a.textContent = 'Old MCP link'; a.dataset.gateLink = 'true'; document.querySelector('main').prepend(a); }""")
    page.locator("[data-gate-link]").click()
    expect(page.locator("[data-settings=window][data-section=mcp]")).to_be_visible()
    assert page.evaluate("window.location.pathname") == "/overview", "the link left the page under the window"
    page.keyboard.press("Escape")
    expect(window).to_have_count(0)
    page.evaluate("() => document.querySelector('[data-gate-link]')?.remove()")

    step("settings: ⌘K finds a Settings section by what it holds, and opens the window on it")
    page.keyboard.press("ControlOrMeta+k")
    box = page.get_by_label("Search pages, actions and tasks", exact=True)
    expect(box).to_be_focused()
    expect(page.get_by_role("option").filter(has_text="Settings ›")).to_have_count(0)
    box.fill("tokens")
    found = page.get_by_role("option").filter(has_text="Settings › MCP")
    expect(found).to_be_visible()
    found.click()
    expect(box).to_be_hidden()
    expect(page.locator("[data-settings=window][data-section=mcp]")).to_be_visible()
    # An Escape inside the palette's 100 ms exit can be lost, so wait it out.
    expect(page.locator("[role=dialog]:not([data-settings])")).to_have_count(0)
    page.keyboard.press("Escape")
    expect(window).to_have_count(0)
    page.keyboard.press("ControlOrMeta+k")
    box.fill("settings")
    page.get_by_role("option").filter(has_text=re.compile(r"^Settings$")).first.click()
    expect(page.locator("[data-settings=window][data-section=general]")).to_be_visible()
    expect(page.locator("[role=dialog]:not([data-settings])")).to_have_count(0)
    page.keyboard.press("Escape")
    expect(window).to_have_count(0)

    # #33: Ctrl+A in the palette was said to move the caret to the start on
    # Linux. Nothing of ours takes the key; this holds the browser's own select all.
    step("palette: Ctrl+A (⌘A on a Mac) selects what was typed, and the next keys replace it")
    page.keyboard.press("ControlOrMeta+k")
    expect(box).to_be_focused()
    box.press_sequentially("pay")
    page.keyboard.press("ControlOrMeta+a")
    assert box.evaluate("el => [el.selectionStart, el.selectionEnd]") == [0, 3], "Ctrl+A did not select the typed text"
    box.press_sequentially("theme")
    expect(box).to_have_value("theme")
    page.keyboard.press("Escape")
    expect(box).to_be_hidden()

    # #291 item 7: the menu also holds the help a person looks for there.
    step("settings: the workspace menu holds the email, Settings ⌘,, Appearance, the help and Sign out, and no account card is left")
    expect(page.locator("aside[aria-label=Navigation]").get_by_role("button", name="Sign out")).to_have_count(0)
    trigger = page.locator("aside[aria-label=Navigation]").get_by_role("button", name=re.compile("^Workspace menu"))
    trigger.click()
    menu = page.get_by_role("menu")
    expect(menu.get_by_role("menuitem")).to_have_text([
        re.compile("^Settings"), re.compile("^Appearance"), re.compile("^Help and docs"),
        re.compile("^Keyboard shortcuts"), re.compile(r"^What's new\s*v\d+\.\d+\.\d+$"), "Sign out",
    ])
    expect(menu).to_contain_text("@")
    expect(menu.locator("[data-menu-help=docs]")).to_have_attribute("target", "_blank")
    news = menu.locator("[data-menu-help=news]")
    assert re.search(r"/releases/tag/v\d+\.\d+\.\d+$", news.get_attribute("href") or ""), "What's new does not open this release"
    menu.get_by_role("menuitem", name=re.compile("^Keyboard shortcuts")).click()
    expect(menu).to_have_count(0)
    sheet = page.get_by_role("dialog", name=re.compile("Keyboard"))
    expect(sheet).to_be_visible()
    page.keyboard.press("Escape")
    expect(sheet).to_have_count(0)
    trigger.click()
    menu.get_by_role("menuitem", name=re.compile("^Settings")).click()
    expect(page.locator("[data-settings=window][data-section=general]")).to_be_visible()
    expect(menu).to_have_count(0)
    page.keyboard.press("Escape")
    expect(window).to_have_count(0)


def github_install_once(page) -> None:
    # GitHub redirects back once, with a single-use code. The page mounts
    # twice on that load (see CLAUDE.md), and issue #187 was the second mount
    # firing the callback again: the two calls raced and left the connection
    # blank. So the assertion is the request count, not only the end state.
    step("github: the connect card lists Contents only where the server runs coding agents")
    scopes = settings_at(page, "github").locator("[data-github-scopes]")
    clone = "Clone a repository for a coding agent's run, with a token for that repository alone"
    expect(scopes).to_have_text("Issues: read and write · Pull requests: read and write · Metadata: read")
    expect(page.get_by_text(clone, exact=True)).to_have_count(0)
    page.route("**/GetWorkspace", coding_github())
    page.route("**/GithubStatus", coding_github())
    window = settings_at(page, "github")
    expect(scopes).to_contain_text("Contents: read and write")
    expect(window.get_by_text(clone, exact=True)).to_be_visible()
    page.unroute_all(behavior="wait")

    step("github: the stub owns one installation")
    body = json.dumps({"installations": [INSTALLATION], "repos": {}}).encode()
    req = urllib.request.Request(f"{STUB}/_stub/reset", data=body, method="POST",
                                 headers={"Content-Type": "application/json"})
    with urllib.request.urlopen(req, timeout=30) as resp:
        assert resp.status == 200, f"stub reset {resp.status}"

    step("github: start the install to get this workspace's nonce")
    started = api(page, "StartGithubInstall", {}) or {}
    url = started.get("url") or json.dumps(started)
    # A dumped payload holds the URL as text, so parsing it would yield a garbage state.
    state = ""
    if url.startswith("http"):
        state = urllib.parse.parse_qs(urllib.parse.urlparse(url).query).get("state", [""])[0]
    assert state, f"StartGithubInstall gave no install URL: {url[:200]}"

    step("github: land on the redirect and finish the install once")
    callbacks: list[str] = []
    answers: list[str] = []
    page.on("request", lambda r: callbacks.append(r.url) if called(r.url, "CompleteGithubInstall") else None)

    def record(resp) -> None:
        if called(resp.url, "CompleteGithubInstall"):
            try:
                answers.append(f"{resp.status} {resp.text()[:1500]}")
            except Exception as exc:  # the document may be gone
                answers.append(f"{resp.status} <body unreadable: {exc}>")

    page.on("response", record)
    page.goto(f"{BASE}/github?code=stub-code&installation_id={INSTALLATION}"
              f"&setup_action=install&state={state}&tab=github")
    # The install lands on /github, which opens Settings › GitHub over the
    # Overview and moves the address to /workspace?tab=github once it is done.
    settle(page, r"/(github|workspace\?tab=github)", "GitHub")
    expect(page.locator("[data-settings=window][data-section=github]")).to_be_visible()
    try:
        expect(page.get_by_text("@stub-org", exact=True)).to_be_visible()
        expect(page.get_by_role("button", name="Sync now", exact=True)).to_be_visible()
    except AssertionError as exc:
        # The server's answer says which check the callback tripped.
        raise AssertionError(f"install did not finish; callback answers: {answers}") from exc
    page.wait_for_timeout(1500)
    assert len(callbacks) == 1, f"CompleteGithubInstall was called {len(callbacks)} times, expected exactly 1"

    step("github: a note says why a run that may edit is skipped while the App may not change code")
    note = page.locator("[data-contents-note]")
    expect(note).to_have_count(0)
    for held, title in (("read", "The GitHub App may read code here, not change it"),
                        ("none", "The GitHub App has no access to code here"), ("write", "")):
        page.route("**/GetWorkspace", coding_github(held))
        page.route("**/GithubStatus", coding_github(held))
        settings_at(page, "github")
        expect(page.get_by_text("@stub-org", exact=True)).to_be_visible()
        if title:
            expect(note).to_have_attribute("data-contents-note", held)
            expect(note).to_contain_text(title)
            expect(note).to_contain_text("accepts Contents: read and write under GitHub Apps")
        else:
            page.wait_for_timeout(500)
            expect(note).to_have_count(0)
        page.unroute_all(behavior="wait")

    # The GitHub poll runs on the server's schedule: a board open with a
    # connected workspace spawns no SyncGithub, and drains the webhook queue
    # only on its timers (none inside the first seconds of a quiet one).
    step("github: a board open makes no sync call")
    syncs: list[str] = []
    page.on("request", lambda r: syncs.append(r.url)
            if called(r.url, "SyncGithub") or called(r.url, "DrainGithubEvents") else None)
    page.goto(f"{BASE}/board")
    settle(page, "/board", "Board")
    page.wait_for_timeout(3000)
    assert not syncs, f"the board open called {syncs}"
    shown = board_columns(page)
    assert shown.get("GitHub") == 0, f"GitHub is connected, the board's data columns are {shown}"


def sheet_server_once(page) -> None:
    # #39: the open sheet kept the values it opened with, and its Save sends every
    # field, so an issue made from the sheet showed no link and the next Save
    # cleared it, and so did a change another tab or GitHub made meanwhile.
    step("sheet: an issue made from it shows its link, another tab's change shows, and Save keeps both")
    pid = api(page, "ListProjects", {})[0]["__jid"]
    repo = api(page, "AddRepo", {"full_name": "ci-org/sheet-repo", "project_id": pid})
    line = {s["name"]: s["id"] for s in api(page, "GetFlowLine", {"with_counts": False})}
    title = f"Sheet sync {uuid.uuid4().hex[:6]}"
    made = api(page, "CreateTask", {"title": title, "project_id": pid, "step_id": line["Incoming"]})
    page.goto(f"{BASE}/board")
    settle(page, "/board", "Board")
    pane = page.locator("[data-task-sheet]")
    page.get_by_role("button", name=title, exact=True).first.click()
    expect(pane.get_by_label("Title", exact=True)).to_have_value(title)
    pane.get_by_role("button", name=re.compile(r"^\+?\s*Issue$")).click()
    pick = pane.get_by_role("combobox").filter(has_text="Pick a repo")
    if pick.count():
        pick.click()
        page.get_by_role("option", name="ci-org/sheet-repo", exact=True).click()
    with page.expect_response("**/CreateIssueFromTask"):
        pane.get_by_role("button", name="Create GitHub issue", exact=True).click()
    link = api(page, "GetTask", {"task_id": made["id"]})["issue_link"]
    assert re.search(r"/issues/\d+$", link), f"the issue made from the sheet is {link!r}"
    expect(pane.get_by_label("GitHub issue link", exact=True)).to_have_value(link)
    expect(pane.get_by_role("button", name="Save", exact=True)).to_have_count(0)

    due = date.today() + timedelta(days=30)
    other = api(page, "GetTask", {"task_id": made["id"]})
    body = {k: other.get(k, "") for k in ("title", "category", "priority", "status", "step_id", "start_date",
                                          "notes", "issue_link", "pr_link", "review_due", "project_id")}
    body.update({"task_id": made["id"], "tags": other.get("tags", []), "estimate": other.get("estimate", 0.0),
                 "due_date": due.isoformat()})
    api(page, "UpdateTask", body)
    with page.expect_response("**/BoardSnapshot"):
        page.get_by_role("button", name="Sync GitHub").first.click()
    expect(pane.get_by_text(f"{due:%b} {due.day}").first).to_be_visible()
    expect(pane.get_by_role("button", name="Save", exact=True)).to_have_count(0)

    pane.get_by_role("combobox", name="Priority", exact=True).click()
    page.get_by_role("option").filter(has_text="High").click()
    with page.expect_response("**/UpdateTask"):
        pane.get_by_role("button", name="Save", exact=True).click()
    kept = api(page, "GetTask", {"task_id": made["id"]})
    seen = {k: kept.get(k) for k in ("priority", "due_date", "issue_link")}
    assert seen == {"priority": "High", "due_date": due.isoformat(), "issue_link": link}, f"after a Save the task is {seen}"
    page.keyboard.press("Escape")
    api(page, "DeleteTask", {"task_id": made["id"]})
    api(page, "RemoveRepo", {"repo_id": repo["id"]})


def repo_cards_once(page) -> None:
    # #272: Import issues opened the first repository whichever was meant, what a
    # switch does was a tooltip, and Disconnect was a full button beside Sync now.
    step("github: Settings has a card a repository with its switches counted, Switches opens its project's tab")
    pid = api(page, "ListProjects", {})[0]["__jid"]
    names = ["ci-org/first-repo", "ci-org/a-second-repository-with-a-long-name"]
    made = [api(page, "AddRepo", {"full_name": n, "project_id": pid}) for n in names]
    page.goto(f"{BASE}/board")
    settle(page, "/board", "Board")
    window = settings_at(page, "github")
    cards = window.locator("[data-repo-card]")
    expect(cards.first).to_be_visible()
    # #291 item 13: a repository's switches are its project's, so this section holds none.
    expect(window.get_by_role("switch")).to_have_count(0)
    card = window.locator(f'[data-repo-card="{names[1]}"]')
    # #291 item 12: a new repository brings its issues in, and sends nothing out.
    expect(card).to_contain_text("2 of 2 from GitHub, 0 of 3 to GitHub")
    card.get_by_role("link", name=f"Switches for {names[1]}", exact=True).click()
    page.wait_for_url(re.compile(r"/project$"))
    expect(page.locator("[data-settings=window]")).to_have_count(0)
    switches = page.locator(f'[data-repo-switches="{names[1]}"]')
    for group, count in (("from-github", 2), ("to-github", 3)):
        expect(switches.locator(f"[data-settings-group={group}]").get_by_role("switch")).to_have_count(count)
    expect(page.locator("main").get_by_role("link", name="Settings", exact=True)).to_have_attribute("aria-current", "page")
    flip = switches.get_by_role("switch", name="Close finished issues", exact=True)
    with page.expect_response("**/SetRepoAutoClose"):
        flip.click()
    expect(flip).to_have_attribute("aria-checked", "true")
    kept = {r["full_name"]: r["auto_close"] for r in api(page, "ListRepos", {})}
    assert kept[names[1]] and not kept[names[0]], f"Close finished issues was saved as {kept}"
    window = settings_at(page, "github")
    card = window.locator(f'[data-repo-card="{names[1]}"]')
    expect(card).to_contain_text("2 of 2 from GitHub, 1 of 3 to GitHub")

    page.set_viewport_size({"width": 390, "height": 844})
    over = page.evaluate("""() => [...document.querySelectorAll('[data-repo-card], [data-repo-card] *')]
        .filter(e => e.scrollWidth > e.clientWidth + 1 && getComputedStyle(e).overflowX !== 'visible').length""")
    wide = card.evaluate("e => Math.round(e.getBoundingClientRect().right)")
    assert over == 0 and wide <= 390, f"on a phone {over} parts of a card are cut and it ends at {wide}px"
    page.set_viewport_size({"width": 1440, "height": 900})

    expect(window.get_by_role("button", name="Disconnect", exact=True)).to_have_count(0)
    window.get_by_role("button", name="More for this connection", exact=True).click()
    expect(page.get_by_role("menuitem", name="Re-sync history")).to_be_visible()
    page.get_by_role("menuitem", name="Disconnect", exact=True).click()
    ask = page.get_by_role("dialog", name="Disconnect GitHub?")
    expect(ask).to_be_visible()
    expect(page.get_by_role("menu")).to_have_count(0)
    assert ask.evaluate("e => e.contains(document.activeElement)"), "the Disconnect question opened without the focus"
    ask.get_by_role("button", name="Cancel", exact=True).click()
    expect(ask).to_be_hidden()

    card.get_by_role("button", name=f"Import issues from {names[1]}", exact=True).click()
    expect(window.get_by_role("heading", name=names[1], exact=True)).to_be_visible()
    expect(window.locator(f"[data-repo-switches-at='{pid}']")).to_contain_text("Settings tab")
    for r in made:
        api(page, "RemoveRepo", {"repo_id": r["id"]})


def auto_issue_once(page) -> None:
    # #221: a repo's switch opens an issue for each task made in its
    # project, and a task GitHub refuses one for is still made, with a toast saying so.
    step("github: the project tab's switch opens an issue for a task made on the board, and says when it cannot")
    page.goto(f"{BASE}/board")
    settle(page, "/board", "Board")
    pid = page.evaluate("localStorage.getItem('flowline_project') || ''")
    assert pid, "the board stored no project"
    full = "ci-org/auto-repo"
    repo = api(page, "AddRepo", {"full_name": full, "project_id": pid})
    card = project_tab(page, pid).locator(f'[data-repo-switches="{full}"]')
    expect(card).to_be_visible()
    switch = card.get_by_role("switch", name="Create an issue for each new task", exact=True)
    expect(switch).to_have_attribute("aria-checked", "false")
    with page.expect_response("**/SetRepoAutoIssue"):
        switch.click()
    expect(page.locator("[data-sonner-toast]").filter(has_text="will open a GitHub issue here")).to_be_visible()
    expect(switch).to_have_attribute("aria-checked", "true")

    def make(title: str) -> dict:
        page.goto(f"{BASE}/board?new=1")
        creator = page.locator("[data-new-task]")
        creator.locator("[data-task-title]").click()
        creator.locator("[data-task-title]").press_sequentially(title)
        with page.expect_response("**/CreateTask"):
            creator.get_by_role("button", name="Create task", exact=True).click()
        expect(creator).to_be_hidden()
        rows = api(page, "ListTasks", {"scope": "all", "q": title}).get("rows", [])
        assert len(rows) == 1, f"{title!r} made {len(rows)} tasks"
        return api(page, "GetTask", {"task_id": rows[0]["id"]})

    linked = make(f"Auto issue {uuid.uuid4().hex[:6]}")
    assert linked.get("gh_repo") == full and re.search(r"/issues/\d+$", linked.get("issue_link", "")), \
        f"the new task is linked to {linked.get('gh_repo')!r} {linked.get('issue_link')!r}"
    body = json.dumps({"method": "POST", "path": f"/repos/{full}/issues", "status": 502, "times": 1}).encode()
    with urllib.request.urlopen(urllib.request.Request(f"{STUB}/_stub/fault", data=body, method="POST",
                                                       headers={"Content-Type": "application/json"}), timeout=30) as resp:
        assert resp.status == 200, f"stub fault {resp.status}"
    plain = make(f"No issue {uuid.uuid4().hex[:6]}")
    assert plain.get("gh_issue_number") == 0 and not plain.get("issue_link"), f"GitHub failed, yet the task is {plain}"
    expect(page.locator("[data-sonner-toast]").filter(
        has_text="The task was made without its GitHub issue. GitHub answered 502.")).to_be_visible()
    api(page, "SetRepoAutoIssue", {"repo_id": repo["id"], "enabled": False})
    for t in (linked, plain):
        api(page, "DeleteTask", {"task_id": t["id"]})
    api(page, "RemoveRepo", {"repo_id": repo["id"]})


def agent_settings_once(page) -> None:
    # #291 item 14: the coding agent, the keys, the limit and Ready for agents
    # are the Agents page's Settings tab, and Pause all agents holds what is
    # queued. A server that can run agents is stood in, as on the bar's steps.
    step("ai: the Settings tab holds the coding agent, both keys and Ready for agents, ticked by what is true")
    stand_in_agents(page)
    window = agent_settings(page)
    expect(window.locator("[data-settings-group=agent]")).to_contain_text("Claude")
    for maker in ("anthropic", "openai"):
        expect(window.locator(f"[data-key-row={maker}]")).to_be_visible()
    items = window.locator("[data-ready-item]")
    expect(items.first).to_be_visible()
    keys = items.evaluate_all("els => els.map(e => e.dataset.readyItem)")
    assert keys[:4] == ["key", "host", "github", "repos"], f"Ready for agents lists {keys}"
    host = bool((api(page, "GetWorkspace", {}).get("github") or {}).get("sandbox_ready"))
    expect(window.locator("[data-ready-item=key]")).to_have_attribute("data-done", "true")
    expect(window.locator("[data-ready-item=host]")).to_have_attribute("data-done", "true" if host else "false")
    if not host:
        expect(window.locator("[data-ready-item=host]")).to_contain_text("Whoever runs this server sets one up.")
    done = items.evaluate_all("els => els.filter(e => e.dataset.done == 'true').length")
    expect(window.locator("[data-ready]")).to_have_attribute("data-ready", f"{done}/{len(keys)}")
    expect(window).to_contain_text(f"{done} of {len(keys)}. Shown here and on each project's Settings tab.")

    step("ai: Pause all agents holds what is queued, the bar says so after a reload, and Resume ends it")
    pause = page.locator("[data-pause]")
    expect(pause).to_have_text("Pause all agents")
    with page.expect_response("**/PauseAgents"):
        pause.click()
    expect(pause).to_have_attribute("data-pause", "on")
    expect(pause).to_have_text("Resume agents")
    expect(page.locator("[data-sonner-toast]").filter(has_text="Queued runs wait until you resume")).to_be_visible()
    assert api(page, "GetAiSettings", {})["paused"] is True, "the pause was not kept"
    page.goto(f"{BASE}/ai")
    bar = page.locator("[data-ai-state]")
    expect(bar).to_have_attribute("data-ai-state", "paused")
    expect(bar.get_by_role("heading", name="Your agents are paused", exact=True)).to_be_visible()
    with page.expect_response("**/PauseAgents"):
        bar.get_by_role("button", name="Resume", exact=True).click()
    expect(bar).to_have_attribute("data-ai-state", "on")
    expect(pause).to_have_attribute("data-pause", "off")
    assert api(page, "GetAiSettings", {})["paused"] is False, "Resume did not clear the pause"

    step("ai: Change agent's Change key closes the form and opens that key's field on the Settings tab")
    bar.get_by_role("button", name="Change agent", exact=True).click()
    form = page.locator("[role=dialog][data-state=open]")
    form.get_by_role("button", name="Change key", exact=True).click()
    row = page.locator("[data-agent-settings] [data-key-row=anthropic]")
    expect(row.get_by_label("Anthropic API key", exact=True)).to_be_visible()
    expect(page.locator("[role=dialog][data-state=open]")).to_have_count(0)
    page.unroute_all(behavior="wait")


def project_tab_once(page) -> None:
    # #291 item 13: a project's repositories, their switches, its agents, its
    # name and Archive are its own Settings tab, beside Ready for agents for it.
    # Settings › Projects lists the projects and opens that tab.
    step("project: Settings › Projects opens a project's own Settings tab, the fourth of its views")
    first = api(page, "ListProjects", {})[0]
    pid, name = first["__jid"], first["name"]
    window = settings_at(page, "projects")
    expect(window.get_by_role("button", name=re.compile("^Actions for "))).to_have_count(0)
    window.locator(f'[data-open-project="{name}"]').click()
    page.wait_for_url(re.compile(r"/project$"))
    expect(page.locator("[data-settings=window]")).to_have_count(0)
    tab = page.locator(f"[data-project-settings='{pid}']")
    expect(tab).to_be_visible()
    views = page.locator("main").get_by_role("link", name=re.compile("^(Board|Flow line|Roadmap|Settings)$"))
    expect(views).to_have_text(["Board", "Flow line", "Roadmap", "Settings"])
    expect(page.locator("main").get_by_role("link", name="Settings", exact=True)).to_have_attribute("aria-current", "page")
    for group in ("repos", "agents", "project", "ready"):
        expect(tab.locator(f"[data-settings-group={group}]")).to_be_visible()

    step("project: a linked repository is a row with its switches, Ready for agents ticks it, and Remove takes it off")
    full = "ci-org/tab-repo"
    api(page, "AddRepo", {"full_name": full, "project_id": pid})
    tab = project_tab(page, pid)
    group = tab.locator("[data-settings-group=repos]")
    expect(group.locator(f"[data-project-repo='{full}']")).to_be_visible()
    expect(tab.locator(f"[data-repo-switches='{full}']")).to_be_visible()
    expect(tab.locator("[data-ready-item=repo]")).to_have_attribute("data-done", "true")
    keys = tab.locator("[data-ready-item]").evaluate_all("els => els.map(e => e.dataset.readyItem)")
    assert keys[:4] == ["key", "repo", "pulls", "host"], f"the project's Ready for agents lists {keys}"
    expect(tab).to_contain_text("Shown here and on the Agents page.")
    if api(page, "GetWorkspace", {}).get("github_connected"):
        group.get_by_role("button", name=re.compile("Link a repository")).click()
        picker = page.locator("[role=dialog][data-state=open]")
        expect(picker).to_be_visible()
        page.keyboard.press("Escape")
        expect(picker).to_have_count(0)
    with page.expect_response("**/RemoveRepo"):
        group.get_by_role("button", name=f"Remove {full}", exact=True).click()
    expect(group.locator(f"[data-project-repo='{full}']")).to_have_count(0)
    assert full not in [r["full_name"] for r in api(page, "ListRepos", {})], f"{full} was not removed"

    step("project: Archive asks first and says what archiving keeps, and Rename saves its name")
    basics = tab.locator("[data-settings-group=project]")
    basics.get_by_role("button", name="Archive", exact=True).click()
    ask = page.get_by_role("dialog", name=f"Archive {name}?")
    expect(ask).to_contain_text("Its tasks, log entries and repositories keep pointing at it.")
    ask.get_by_role("button", name="Cancel", exact=True).click()
    expect(ask).to_be_hidden()
    assert next(p for p in api(page, "ListProjects", {}) if p["__jid"] == pid)["active"], "Cancel archived the project"
    basics.get_by_role("button", name="Rename", exact=True).click()
    dialog = page.locator("[role=dialog][data-state=open]")
    field = dialog.get_by_label("Name", exact=True)
    expect(field).to_have_value(name)
    field.fill(f"{name} renamed")
    with page.expect_response("**/SaveProject"):
        dialog.get_by_role("button", name="Save", exact=True).click()
    expect(dialog).to_have_count(0)
    expect(basics).to_contain_text(f"{name} renamed")
    api(page, "SaveProject", {"project_id": pid, "name": name, "description": first.get("description") or ""})

    step("phone: a project's Settings tab is one column, and nothing runs past the screen")
    page.set_viewport_size({"width": 390, "height": 844})
    project_tab(page, pid)
    wide = page.evaluate("document.documentElement.scrollWidth")
    assert wide <= 390, f"a project's Settings tab is {wide} px wide on a phone"
    page.set_viewport_size({"width": 1280, "height": 900})


def sheet_review_by_once(page) -> None:
    # #42: the sheet showed Review by on every step the move dialog asks a hand-off
    # for (blocked ones too) and wherever a date was set, so it followed a task off review.
    step("sheet: Review by shows on a hand-off step only, not after the task leaves it")
    pid = api(page, "ListProjects", {})[0]["__jid"]
    line = {s["name"]: s["id"] for s in api(page, "GetFlowLine", {"with_counts": False})}
    title = f"Review by {uuid.uuid4().hex[:6]}"
    made = api(page, "CreateTask", {"title": title, "project_id": pid, "step_id": line["Building"]})
    api(page, "SetMoveInfo", {"task_id": made["id"], "review_due": (date.today() + timedelta(days=3)).isoformat(),
                              "pr_link": "https://github.com/ci-org/sheet-repo/pull/7", "note": ""})
    page.goto(f"{BASE}/board")
    settle(page, "/board", "Board")
    pane = page.locator("[data-task-sheet]")

    def review_rows(on: str) -> int:
        api(page, "MoveTask", {"task_id": made["id"], "step_id": line[on]})
        page.goto(f"{BASE}/board?task={made['id']}")
        expect(pane.get_by_label("Title", exact=True)).to_have_value(title)
        expect(pane.get_by_text(on, exact=True).first).to_be_visible()
        return pane.get_by_text("Review by", exact=True).count()

    seen = {on: review_rows(on) for on in ("In review", "Building")}
    assert seen == {"In review": 1, "Building": 0}, f"Review by rows by step: {seen}"
    page.keyboard.press("Escape")
    api(page, "DeleteTask", {"task_id": made["id"]})


def board_columns(page) -> dict:
    """The board's data columns on screen, by label: how far the first row's
    cell sits from its head (0 when they line up, None for a hidden cell)."""
    return page.evaluate("""() => {
        const row = document.querySelector('[data-task-row]');
        const cellOf = {1: 0, 2: 1, 3: 2};
        const out = {};
        for (const head of document.querySelectorAll('[data-board-heads] [data-head]')) {
            const i = Number(head.dataset.head);
            if (!(i in cellOf) || head.getBoundingClientRect().width === 0) continue;
            const cell = row.querySelector(`[data-col="${cellOf[i]}"]`).getBoundingClientRect();
            out[head.innerText.trim()] = cell.width > 0
                ? Math.round(cell.left - head.getBoundingClientRect().left) : null;
        }
        return out;
    }""")


def step_shapes(page) -> dict:
    """Each step group on the board, by name: whether it is empty (its header
    alone), its height, whether its header is filled, sits over a hairline and
    is sticky, and the size of the step's name in px. The page's own colour
    is no fill at any opacity: a pinned header is a material (R19)."""
    return page.evaluate("""() => {
        const rgb = c => {
            const n = (c.match(/[\\d.]+/g) || []).map(Number);
            return c.startsWith('color(') ? n.slice(0, 3).map(v => v * 255) : n.slice(0, 3);
        };
        const canvas = rgb(getComputedStyle(document.body).backgroundColor);
        const own = c => c === 'rgba(0, 0, 0, 0)' || rgb(c).every((v, i) => Math.abs(v - canvas[i]) <= 2);
        const out = {};
        for (const group of document.querySelectorAll('.board-rows [data-step]')) {
            const head = getComputedStyle(group.firstElementChild);
            const label = group.getAttribute('aria-label');
            const name = [...group.firstElementChild.querySelectorAll('span')].find(s => s.textContent.trim() === label);
            out[label] = {
                name_px: name ? parseFloat(getComputedStyle(name).fontSize) : null,
                fold: group.dataset.fold || null,
                height: Math.round(group.getBoundingClientRect().height),
                filled: !own(head.backgroundColor),
                hairline: head.borderBottomWidth === '1px',
                sticky: head.position === 'sticky',
            };
        }
        return out;
    }""")


def step_line(page) -> dict:
    """The step line: where its top sits in the window, how far the page has
    scrolled, the step it marks and each step's load in percent."""
    return page.evaluate("""() => {
        const line = document.querySelector('[data-step-line]');
        const name = el => el.innerText.replace(/\\s+/g, ' ').replace(/ \\d+$/, '').trim();
        const loads = {};
        for (const tab of line.querySelectorAll('li')) {
            loads[name(tab.querySelector('button'))] = Number(tab.querySelector('[data-load]').dataset.load);
        }
        const marked = line.querySelector('[aria-current=location]');
        return {top: Math.round(line.getBoundingClientRect().top), scrolled: Math.round(scrollY),
                marked: marked ? name(marked) : '', loads};
    }""")


STRIP = """el => {
    const box = el.getBoundingClientRect(), css = getComputedStyle(el), mark = el.querySelector('[aria-current=location]');
    const at = mark ? mark.getBoundingClientRect() : null;
    return {hidden: el.scrollWidth - el.clientWidth, left: Math.round(el.scrollLeft), more: el.getAttribute('data-more'),
            fade: css.maskImage && css.maskImage !== 'none' ? css.maskImage.slice(0, 26) : 'none', snap: css.scrollSnapType,
            starts: [...el.children].map(e => Math.round(e.getBoundingClientRect().left - box.left)),
            marked: at ? [Math.round(at.left - box.left), Math.round(box.right - at.right)] : null};
}"""


def scroll_strips_once(page) -> None:
    # #102: a strip that scrolls sideways showed nothing where it was cut. The
    # step line has room for this flow line's four steps, so it is squeezed.
    step("strips: a step line that is cut fades that side, rests on a step and keeps the marked one clear")
    page.goto(f"{BASE}/board")
    settle(page, "/board", "Board")
    expect(page.locator("[data-task-row]").first).to_be_visible()
    line = page.locator("[data-step-line]")
    line.evaluate("el => { el.style.maxWidth = '230px'; }")
    page.wait_for_timeout(400)
    cut = line.evaluate(STRIP)
    assert cut["hidden"] > 40, f"the squeezed step line hides too little to judge: {cut}"
    assert cut["more"] == "end" and cut["fade"] != "none", \
        f"the step line hides {cut['hidden']} px on its right and shows no fade: {cut}"
    line.evaluate("el => el.scrollTo({left: 30, behavior: 'instant'})")
    page.wait_for_timeout(500)
    rest = line.evaluate(STRIP)
    assert rest["left"] in (0, rest["hidden"]) or 24 in rest["starts"] or 23 in rest["starts"] or 25 in rest["starts"], \
        f"the step line came to rest between two steps: {rest}"
    line.get_by_role("button", name=re.compile("^Done")).click()
    page.wait_for_function("() => document.querySelector('[data-step-line]').getAttribute('data-more') === 'start'")
    page.wait_for_timeout(400)
    done = line.evaluate(STRIP)
    assert done["fade"] != "none" and done["marked"][0] >= 24 and done["marked"][1] >= -1, \
        f"the marked step is not clear of the side that fades (px from the left, from the right): {done}"
    line.evaluate("el => { el.style.maxWidth = ''; }")
    page.wait_for_timeout(400)
    whole = line.evaluate(STRIP)
    assert whole["hidden"] <= 0 and whole["more"] == "" and whole["fade"] == "none", f"a step line that fits still fades: {whole}"

    # R13: a phone has no strip of Workspace tabs now. More opens Settings as a
    # full-screen sheet listing its sections, the way a phone's own Settings
    # does: a row opens its section, More goes back to the list. #291 item 8:
    # the sheet is titled More, with Agents and Help and docs above Settings.
    step("phone: More is a full-screen sheet, Agents and Help and docs above a Settings list, and a row opens its section")
    page.set_viewport_size({"width": 390, "height": 844})
    page.goto(f"{BASE}/overview")
    settle(page, "/overview", "Overview")
    page.get_by_role("navigation", name="Pages", exact=True).get_by_role("button", name="More", exact=True).click()
    sheet = page.locator("[data-settings=window]")
    expect(sheet).to_have_attribute("data-section", "")
    # The laid out box: the sheet scales in, and a box read then is smaller.
    box = sheet.evaluate("el => [el.offsetLeft, el.offsetTop, el.offsetWidth, el.offsetHeight]")
    assert box == [0, 0, 390, 844], f"the Settings sheet is not the whole screen: {box}"
    rows = sheet.locator("[data-settings-item]")
    expect(rows).to_have_count(7)
    top = sheet.locator("[data-more-top]")
    expect(top.get_by_role("link")).to_have_text([re.compile("^Agents"), re.compile("^Help and docs")])
    expect(top.get_by_role("link", name=re.compile("^Help and docs"))).to_have_attribute("target", "_blank")
    expect(page.get_by_role("dialog", name="More", exact=True)).to_be_visible()
    expect(sheet.get_by_role("heading", name="Settings", exact=True)).to_be_visible()
    title = sheet.evaluate("el => el.querySelector('span.text-section').innerText.trim()")
    assert title == "More", f"the phone's sheet is titled {title!r}, not More"
    above = sheet.evaluate("el => el.querySelector('[data-more-top]').getBoundingClientRect().bottom <= el.querySelector('[data-settings-item]').getBoundingClientRect().top")
    assert above, "Agents and Help and docs are not above the settings"
    short = sheet.locator("[data-settings-item], [data-more-top] a").evaluate_all("els => els.map(el => el.offsetHeight).filter(h => h < 44)")
    assert short == [], f"rows in the Settings list are {short} px tall"
    rows.filter(has_text="Appearance").click()
    expect(sheet).to_have_attribute("data-section", "appearance")
    expect(sheet.get_by_role("heading", name="Appearance", exact=True)).to_be_visible()
    sheet.get_by_role("button", name="More", exact=True).click()
    expect(sheet).to_have_attribute("data-section", "")
    sheet.get_by_role("button", name="Done", exact=True).click()
    expect(sheet).to_have_count(0)
    page.set_viewport_size({"width": 1280, "height": 900})


def new_task_still_once(page) -> None:
    # #10: a pick changed a chip's width, so More slid along the row (34 px at
    # 1440) or wrapped, and the field under the pointer moved. Every chip a pick
    # changes keeps one width, and nothing in the dialog moves.
    step("new task: picking a step, a date and a priority moves no chip, More or field, on a desktop and a phone")
    places = """() => {
        const d = document.querySelector('[data-new-task]');
        const at = el => { const b = el.getBoundingClientRect(); return [Math.round(b.left), Math.round(b.top)]; };
        const more = [...d.querySelectorAll('button[aria-expanded]')].find(b => /^(More|Less)$/.test(b.innerText.trim()));
        const date = [...d.querySelectorAll('button')].find(b => /^(Due date|\\w{3}, \\w{3} \\d+)$/.test(b.innerText.trim()));
        return {more: at(more), date: at(date), category: at(d.querySelector('#task-category')),
                ...Object.fromEntries(['Project', 'Step', 'Priority'].map(n => [n, at(d.querySelector(`[aria-label=${n}]`))]))};
    }"""
    for width, height in ((1280, 900), (390, 844)):
        page.set_viewport_size({"width": width, "height": height})
        page.goto(f"{BASE}/board?new=1")
        dialog = page.locator("[data-new-task]")
        expect(dialog).to_be_visible()
        dialog.get_by_role("button", name="More", exact=True).click()
        expect(dialog.locator("#task-category")).to_be_visible()
        page.wait_for_timeout(300)
        was = page.evaluate(places)
        moved = {}

        def check(what: str) -> None:
            page.wait_for_timeout(250)
            now = page.evaluate(places)
            moved.update({f"{what}: {k}": [was[k], v] for k, v in now.items() if v != was[k]})

        dialog.get_by_role("combobox", name="Step").click()
        page.get_by_role("option", name=HANDOFF).click()
        check("step")
        dialog.get_by_role("button", name="Due date").click()
        page.locator("[data-radix-popper-content-wrapper] button[type=button]").get_by_text("28", exact=True).last.click()
        check("date")
        for pick in ("Medium", "High", "Low"):
            dialog.get_by_role("combobox", name="Priority").click()
            page.get_by_role("option", name=pick, exact=True).click()
            check(pick)
        assert not moved, f"at {width} px a pick moved what is beside it (was, now): {moved}"
        dialog.get_by_role("button", name="Cancel", exact=True).click()
        expect(dialog).to_be_hidden()
    page.set_viewport_size({"width": 1280, "height": 900})


def drop_on(page, title: str, label: str) -> None:
    """Drag the row with this title onto the step with this name, through the
    drag events the board listens to."""
    page.evaluate("""([title, label]) => {
        const row = [...document.querySelectorAll('[data-task-row]')].find(el => el.innerText.includes(title));
        const target = document.querySelector(`.board-rows [data-step][aria-label="${label}"]`).firstElementChild;
        const data = new DataTransfer();
        const fire = (el, type) => el.dispatchEvent(
            new DragEvent(type, {bubbles: true, cancelable: true, dataTransfer: data}));
        fire(row, 'dragstart');
        fire(target, 'dragover');
        fire(target, 'drop');
        fire(row, 'dragend');
    }""", [title, label])


# Keeps what a move animates: each row or row's copy that is sent on its way
# and each step that is flashed in the line bar, whenever they happen.
WATCH_MOVES = """() => {
    window.__flown = [];
    window.__flashed = [];
    const real = Element.prototype.animate;
    Element.prototype.animate = function (frames, timing) {
        const what = this.hasAttribute('data-task-row') ? 'row' : this.hasAttribute('data-row-ghost') ? 'copy' : '';
        if (what) window.__flown.push({what, from: frames[0].transform, to: frames[1].transform,
                                       fades: frames[1].opacity === 0, ms: timing.duration, easing: timing.easing});
        return real.call(this, frames, timing);
    };
    new MutationObserver(seen => seen.forEach(one => one.target.hasAttribute('data-flash')
        && window.__flashed.push(one.target.innerText.trim().split(/\\s/)[0])))
        .observe(document.querySelector('[data-step-line]'), {attributes: true, subtree: true, attributeFilter: ['data-flash']});
}"""


def move_motion_once(page, title: str) -> None:
    # Issue #94: a moved row was simply somewhere else. It travels from where
    # it was (first, last, invert, play); where its step draws no rows, a copy
    # slides out toward it and the step flashes in the line bar. The task
    # starts and ends in the first step, under a "Moved to" toast.
    step("board: a moved row travels to its new place, or toward a step that is closed, and not under reduced motion")
    page.evaluate(WATCH_MOVES)
    moves = "() => ({flown: window.__flown.splice(0), flashed: window.__flashed.splice(0)})"
    row = page.locator("[data-task-row]").filter(has_text=title).first
    top = "el => el.getBoundingClientRect().top"
    # The step before this one dropped the row twice and its last flight is
    # still on its way. A row is measured at rest: read in flight, this and
    # the board's own reading fall a frame apart (2.4 px on dev's CI).
    flying = page.locator("[data-travel]")
    expect(flying).to_have_count(0)
    was = row.evaluate(top)
    drop_on(page, title, WORK)
    expect(page.locator(f"[data-step][aria-label='{WORK}']").get_by_role("button", name=title, exact=True)).to_be_visible()
    page.wait_for_timeout(500)
    seen = page.evaluate(moves)
    assert len(seen["flown"]) == 1 and seen["flown"][0]["what"] == "row", f"a row dropped on {WORK} did not travel: {seen}"
    flight = seen["flown"][0]
    assert flight["ms"] == 260 and flight["easing"].startswith("cubic-bezier") and flight["to"] == "none", (
        f"the row's flight is {flight}")
    came = float(re.search(r",\s*(-?[\d.]+)px\)", flight["from"]).group(1))
    expect(flying).to_have_count(0)
    now = row.evaluate(top)
    assert abs(came - (was - now)) < 1.5, f"the row flew from {came} px away, and it was {was - now} px away: {flight}"

    page.emulate_media(reduced_motion="reduce")
    drop_on(page, title, FIRST)
    expect(page.locator(f"[data-step][aria-label='{FIRST}']").get_by_role("button", name=title, exact=True)).to_be_visible()
    page.wait_for_timeout(400)
    seen = page.evaluate(moves)
    assert seen == {"flown": [], "flashed": []}, f"under reduced motion a move animated: {seen}"
    page.emulate_media(reduced_motion="no-preference")

    drop_on(page, title, "Done")
    expect(page.locator("[data-task-row]")).to_have_count(0)
    page.wait_for_timeout(500)
    seen = page.evaluate(moves)
    assert [f["what"] for f in seen["flown"]] == ["copy"] and seen["flown"][0]["fades"] and seen["flashed"] == ["Done"], (
        f"a row dropped on Done, which is closed, did not slide out toward it and flash it: {seen}")
    expect(page.locator("[data-row-ghost]")).to_have_count(0)
    expect(page.locator("[data-flash]")).to_have_count(0)
    page.locator("[data-sonner-toast]").filter(has_text="Moved to Done").get_by_role("button", name="Undo").click()
    expect(page.locator(f"[data-step][aria-label='{FIRST}']").get_by_role("button", name=title, exact=True)).to_be_visible()
    expect(page.locator(f"[data-step][aria-label='{WORK}']")).to_have_attribute("data-fold", "true")


def undo_place_once(page) -> None:
    # #11: Undo put a task back on its step at the step's end, so the next load
    # showed the middle one last. It goes back beside the row it was next to.
    step("board: Undo puts a moved task back where it was in its step, and a reload keeps it there")
    pid = api(page, "ListProjects", {})[0]["__jid"]
    line = {s["name"]: s["id"] for s in api(page, "GetFlowLine", {"with_counts": False})}
    tag = uuid.uuid4().hex[:6]
    for n in (1, 2, 3):
        api(page, "CreateTask", {"title": f"Undo place {tag} {n}", "project_id": pid, "step_id": line["Design"]})
    rows = page.locator(".board-rows [data-step][aria-label='Design'] [data-task-open]").filter(has_text=tag)
    moved = lambda r: called(r.url, "MoveTask")
    page.goto(f"{BASE}/board")
    settle(page, "/board", "Board")
    expect(rows).to_have_count(3)
    was = rows.all_inner_texts()
    with page.expect_response(moved):
        drop_on(page, was[1], WORK)
    expect(rows).to_have_count(2)
    with page.expect_response(moved):
        page.locator("[data-sonner-toast]").filter(has_text=f"Moved to {WORK}").get_by_role("button", name="Undo").click()
    expect(rows).to_have_count(3)
    assert rows.all_inner_texts() == was, f"after Undo the step's rows are {rows.all_inner_texts()}, they were {was}"
    page.goto(f"{BASE}/board")
    settle(page, "/board", "Board")
    expect(rows).to_have_count(3)
    assert rows.all_inner_texts() == was, f"after Undo and a reload the rows are {rows.all_inner_texts()}, they were {was}"


def sheet_place(page) -> dict:
    """Where the open task sheet sits: docked or over a scrim, full height or
    not, whether the board keeps room for it, and how many parts of the board
    (heads, rows and their cells, the toolbar's right end, New task) it covers."""
    return page.evaluate("""() => {
        const box = el => el.getBoundingClientRect();
        const sheet = document.querySelector('[data-task-sheet]');
        const s = box(sheet);
        const parts = [...document.querySelectorAll('[data-board-heads] [data-head], [data-task-row], '
            + '[data-task-row] [data-col], [data-board-count], [data-board-search]')];
        for (const b of document.querySelectorAll('main button')) {
            if (/^New task/.test(b.innerText.trim())) parts.push(b);
        }
        const covered = parts.filter(el => {
            const b = box(el);
            return b.width > 0 && b.right > s.left + 0.5 && b.left < s.right;
        });
        const page = document.querySelector('[data-pane]');
        return {
            beside: sheet.dataset.beside,
            scrim: !!document.querySelector('[data-slot=sheet-overlay]'),
            pane: page ? page.dataset.pane : 'none',
            full_height: Math.round(s.top) === 0 && Math.round(s.bottom) === innerHeight,
            under: covered.length,
        };
    }""")


def row_tracks(page) -> dict:
    """The first board row's grid: its tracks in px, the title's cap from the
    stylesheet, the column gap, and how far Due starts after the title."""
    return page.evaluate("""() => {
        const row = document.querySelector('[data-task-row]');
        const style = getComputedStyle(row);
        const base = getComputedStyle(document.documentElement);
        const title = row.children[0].getBoundingClientRect();
        const due = row.querySelector('[data-col="0"]').getBoundingClientRect();
        return {
            tracks: style.gridTemplateColumns.split(' ').map(parseFloat),
            cap: parseFloat(base.getPropertyValue('--row-title')) * parseFloat(base.fontSize),
            gap: parseFloat(style.columnGap),
            due_after_title: Math.round(due.left - title.right),
        };
    }""")


def api(page, name: str, body: dict):
    """A walker call as the signed-in browser makes it; the first report."""
    return page.evaluate(CALL, [spawn_url(name), body])


def stood_run(task_id: str, **more) -> dict:
    """A coding run as ListRuns reports one. CI's server has no sandbox host, so none is real."""
    return {"id": "a1b2c3d4e5f60718293a4b5c", "task_id": task_id, "responsibility_id": "", "key": "implement",
            "status": "done", "pr_repo": "stub-org/ai-repo", "pr_number": 0, "head_sha": "", "verdict": "",
            "comments": 0, "blocking": 0, "summary": "", "review_url": "", "error": "",
            "model": "anthropic:claude-sonnet-5-5", "tokens_in": 0, "tokens_out": 0, "cost_usd": 0.0, "attempts": 1,
            "next_try_at": "", "queued_at": "2026-12-17T07:59:00Z", "started_at": "2026-12-17T08:00:00Z",
            "finished_at": "2026-12-17T08:02:00Z", "kind": "implement", "agent": "claude", "branch": "", "seq": 0,
            "cancel": False, "ask_until": "", "ask": {"ref": "", "tool": "", "title": "", "body": "", "options": [],
                                                    "answer": "", "asked_at": ""}, "may_edit": False, "pushed": False,
            "steps": 0, "limits": {"seconds": 1800, "steps": 300, "cost_cents": 500}, "waited": 0, **more}


def answer_with(rows: list):
    """Stands rows in for a walker's own list reply, kept in its own shape."""
    def answer(route) -> None:
        real = route.fetch()
        data = real.json()
        fields = data["data"].get("fields") or {}
        held = fields if "reports" in fields else data["data"]
        held["reports"] = [rows]
        route.fulfill(response=real, json=data)
    return answer


def role_chip_working_once(page, task_id: str) -> None:
    # #196: while a role's agent codes a task, the row says so as AI's work,
    # dashed teal. Since R3 of the polish audit that is the AI column's chip:
    # the row has no role chip. Only the row's state is stood in.
    step("board: a task its agent is coding shows Coding in the AI column, dashed, as AI's work")

    def coding(node) -> None:
        if isinstance(node, dict):
            if node.get("id") == task_id:
                node.update({"ai_state": "coding"})
            for value in node.values():
                coding(value)
        elif isinstance(node, list):
            for value in node:
                coding(value)

    def answer(route) -> None:
        real = route.fetch()
        data = real.json()
        coding(data)
        route.fulfill(response=real, json=data)

    page.route("**/BoardSnapshot", answer)
    page.goto(f"{BASE}/board")
    settle(page, "/board", "Board")
    chip = page.locator(f"[data-task-row='{task_id}'] [data-col='2'] .ai-chip").filter(visible=True)
    expect(chip).to_have_text("Coding")
    expect(page.locator("[data-role-chip]")).to_have_count(0)
    edges = chip.evaluate("e => [getComputedStyle(e).borderTopStyle, getComputedStyle(e).borderTopColor]")
    ai = page.evaluate("() => { const s = document.createElement('span'); s.style.color = 'var(--ai)';"
                       " document.body.append(s); const c = getComputedStyle(s).color; s.remove(); return c; }")
    assert edges == ["dashed", ai], f"a coding task's chip is drawn {edges}, not dashed in {ai}"
    found = page.evaluate(DASHED, f"[data-task-row='{task_id}']")
    assert found == ["Coding"], f"the coding row's dashed edges are {found}"
    page.unroute_all(behavior="wait")


def ai_chip_catches_up(page, task_id: str) -> None:
    # A run can end between the board's read and the sheet's first read, and the
    # board's poll shows it only up to 60 s later. This board answers from before
    # it ended, so only the sheet can correct the row.
    step("ai: a row still showing Queued catches up when its sheet finds the run ended")

    def rewind(node) -> None:
        if isinstance(node, dict):
            if node.get("id") == task_id:
                node.update({"ai_state": "queued"})
            for value in node.values():
                rewind(value)
        elif isinstance(node, list):
            for value in node:
                rewind(value)

    def behind(route) -> None:
        answer = route.fetch()
        data = answer.json()
        rewind(data)
        route.fulfill(response=answer, json=data)

    page.route("**/BoardSnapshot", behind)
    page.route("**/ListRuns", answer_with([stood_run(task_id, verdict="valid",
                                                     verdict_note="Ready says **valid**.")]))
    page.goto(f"{BASE}/board")
    settle(page, "/board", "Board")
    row = page.locator(f"[data-task-row='{task_id}']")
    chip = row.locator(".ai-chip").filter(visible=True)
    expect(chip).to_have_text("Queued")
    page.unroute("**/BoardSnapshot")
    row.get_by_text("Built by AI", exact=True).click()
    runs = page.get_by_role("region", name="AI runs")
    expect(runs.get_by_role("button", name="Coding run")).to_contain_text("Done")
    expect(chip).to_have_count(0, timeout=15_000)
    step("sheet: a coding run's card shows its verdict and the comment it gave, as Markdown (#276)")
    verdict = runs.locator("[data-run-verdict=valid]")
    expect(verdict).to_contain_text("Verdict valid")
    expect(verdict.locator("strong")).to_have_text("valid")
    page.unroute_all(behavior="wait")


def chat_box_once(panel, composer) -> None:
    # #273: the message was a one-line field, so a long question scrolled out of
    # sight, and the questions sat at the top of the panel, far from it.
    step("chat: the box grows with its message, Shift+Enter starts a line, and the questions sit just above it")
    box = panel.locator("[data-chat-box]")
    send = panel.get_by_role("button", name="Send", exact=True)
    composer.fill("")
    expect(send).to_be_disabled()
    muted = send.evaluate("e => getComputedStyle(e).backgroundColor")
    last, top = panel.locator("[data-chat-suggest]").last.bounding_box(), box.bounding_box()
    gap = top["y"] - last["y"] - last["height"]
    assert 0 <= gap <= 48, f"the questions end {gap:.0f}px above the message box"
    chip = panel.locator("[data-chat-repo]").bounding_box()
    field = composer.bounding_box()
    assert field["width"] >= top["width"] - 24 and chip["y"] >= field["y"] + field["height"], \
        f"the chip at {chip} shares the row of the field at {field}"

    composer.press_sequentially("What is late?")
    expect(send).to_be_enabled()
    page = panel.page
    page.wait_for_function("([e, was]) => getComputedStyle(e).backgroundColor !== was", arg=[send.element_handle(), muted])
    composer.press("Shift+Enter")
    composer.press_sequentially("And why?")
    expect(composer).to_have_value("What is late?\nAnd why?")
    two = composer.bounding_box()["height"]
    assert two >= field["height"] + 16, f"two lines are {two}px tall, one is {field['height']}px"
    composer.fill("\n".join(f"line {n}" for n in range(30)))
    tall = composer.evaluate("e => [e.clientHeight, e.scrollHeight, getComputedStyle(e).overflowY]")
    assert tall[0] == 160 and tall[1] > 160 and tall[2] == "auto", f"thirty lines are drawn as {tall}"
    composer.fill("")
    page.wait_for_function("([e, h]) => Math.abs(e.getBoundingClientRect().height - h) < 1",
                           arg=[composer.element_handle(), field["height"]])


def chat_once(page) -> None:
    # The chat replaced Ask (#197). The gated server has no sandbox host, so the
    # chat's replies are this step's: StartChat and ListChatEvents are stood in
    # on top of the real calls. acp_gate.py drives whole chats on a server with one.
    stamp = "2026-12-19T08:00:00Z"
    view = {"id": "n:ChatSession:00000000-0000-4000-8000-0000000000c1", "title": "What is stuck?",
            "project_id": "", "repo": "", "status": "queued", "created_at": stamp, "last_at": stamp,
            "asks": [{"n": 1, "text": "What is stuck?", "at": stamp, "after": 0, "end": ""}],
            "answered": 0, "ready": False, "seq": 0, "agent": "claude", "model": "anthropic:claude-sonnet-5-5"}
    rows: list = []
    started: list = []

    def event(seq: int, kind: str, **more) -> dict:
        return {"seq": seq, "first_seq": seq, "attempt": 1, "kind": kind, "ref": f"e{seq}", "tool": "",
                "status": "", "title": "", "path": "", "body": "", "at": stamp, **more}

    def stand_in(build):
        def answer(route) -> None:
            real = route.fetch()
            data = real.json()
            data["data"]["reports"] = [build(route.request.post_data_json["fields"])]
            route.fulfill(response=real, json=data)
        return answer

    def start(fields: dict) -> dict:
        started.append(fields)
        return {"ok": True, "chat": dict(view)}

    def events(fields: dict) -> dict:
        new = [r for r in rows if r["seq"] > fields["after"]]
        return {"chat": dict(view), "rows": new, "last_seq": new[-1]["seq"] if new else fields["after"],
                "has_more": False}

    # The Chat button is the header's last item, at the page's top right, not
    # a button floating over the rows (#216).
    step("chat: the Chat button at the top right of the board's header opens the chat docked beside the page")
    page.route("**/StartChat", stand_in(start))
    page.route("**/ListChatEvents", stand_in(events))
    page.set_viewport_size({"width": 1280, "height": 900})
    page.goto(f"{BASE}/board")
    settle(page, "/board", "Board")
    launcher = page.locator("[data-chat-launcher]")
    expect(launcher).to_be_visible()
    spot = launcher.bounding_box()
    new_task = page.get_by_role("button", name="New task", exact=True).filter(visible=True).first.bounding_box()
    assert 1280 - spot["x"] - spot["width"] <= 32 and spot["y"] < 64 and new_task["x"] + new_task["width"] <= spot["x"], \
        f"the Chat button is at {spot}, New task at {new_task}"
    launcher.click()
    panel = page.locator("[data-chat-panel=docked]")
    expect(panel).to_be_visible()
    expect(launcher).to_have_attribute("aria-pressed", "true")
    composer = panel.locator("[data-chat-input]")
    expect(composer).to_be_focused()
    # R22 of the polish audit: a new chat opens on three questions it answers, a
    # question fills the composer and sends nothing, the head names no model,
    # and the repository is a chip in the composer's box.
    expect(panel.locator("[data-chat-start]")).to_have_text("Ask about your work")
    expect(panel.locator("[data-chat-suggest]")).to_have_text(
        ["What is late, and why?", "What waits on review?", "Write today's standup"])
    panel.locator("[data-chat-suggest]").last.click()
    expect(composer).to_have_value("Write today's standup")
    assert not started, f"a question sent itself: {started}"
    head = panel.evaluate("p => p.firstElementChild.innerText")
    assert "SDK" not in head and "onnet" not in head, f"the chat's head still names the model: {head!r}"
    repo = panel.locator("[data-chat-repo]")
    expect(repo).to_have_text("+ Repository")
    repo.click()
    expect(repo).to_have_attribute("aria-pressed", "true")
    repo.click()
    expect(repo).to_have_attribute("aria-pressed", "false")
    chat_box_once(panel, composer)
    assert not started, f"a new line sent the message: {started}"
    side = panel.bounding_box()
    assert round(side["x"] + side["width"]) == 1280 and round(side["height"]) == 900, f"the docked chat is {side}"

    step("chat: a message waits on Starting the agent, then Answering, then shows the answer")
    composer.fill("What is stuck?")
    composer.press("Enter")
    waiting = panel.locator("[data-chat-waiting]")
    expect(waiting).to_contain_text("Starting the agent")
    expect(panel.locator("[data-chat-ask]")).to_have_text("What is stuck?")
    assert [(f["text"], f["with_repo"]) for f in started] == [("What is stuck?", False)], started
    view.update({"status": "running", "ready": True})
    expect(waiting).to_contain_text("Answering")
    rows.extend([event(1, "step", tool="other", status="completed", title="list_tasks"),
                 event(2, "message", body="One task is **blocked**."),
                 event(3, "turn", ref="1", status="end_turn")])
    view.update({"answered": 1, "seq": 3})
    expect(panel.locator("[data-moment='message'] strong")).to_have_text("blocked")
    expect(waiting).to_have_count(0)
    expect(panel.locator("[data-chat-steps='1'] summary")).to_have_text("1 step")
    expect(panel.locator("[data-chat-repo]")).to_have_count(0)
    expect(composer).to_be_editable()
    expect(composer).to_have_attribute("placeholder", "Ask a follow-up")

    step("chat: a task it makes or moves shows on the page beside it at once, and an old answer reloads nothing")
    pid = page.evaluate("localStorage.getItem('flowline_project') || ''")
    title = f"From the chat {uuid.uuid4().hex[:6]}"
    made = api(page, "CreateTask", {"title": title, "project_id": pid})
    expect(page.locator("[data-task-row]").filter(has_text=title)).to_have_count(0)
    view["asks"].append({"n": 2, "text": "Add it", "at": stamp, "after": 3, "end": ""})
    page.route("**/SendChat", stand_in(lambda fields: {"ok": True, "chat": dict(view)}))
    composer.fill("Add it")
    composer.press("Enter")
    expect(waiting).to_contain_text("Answering")
    rows.append(event(4, "step", tool="other", status="completed", title="mcp__flowline__create_task"))
    expect(page.locator("[data-task-row]").filter(has_text=title)).to_be_visible(timeout=8000)
    rows.append(event(5, "turn", ref="2", status="end_turn"))
    view.update({"answered": 2, "seq": 5})
    expect(waiting).to_have_count(0)
    api(page, "DeleteTask", {"task_id": made["id"]})

    step("chat: Close lets the Chat button go, the shortcut opens the same chat, and the button closes it")
    panel.get_by_role("button", name="Close the chat", exact=True).click()
    expect(panel).to_have_count(0)
    expect(launcher).to_have_attribute("aria-pressed", "false")
    page.keyboard.press("ControlOrMeta+/")
    expect(panel.locator("[data-chat-ask]").first).to_have_text("What is stuck?")
    expect(launcher).to_have_attribute("aria-pressed", "true")
    launcher.click()
    expect(panel).to_have_count(0)
    launcher.click()
    expect(panel.locator("[data-chat-ask]").first).to_have_text("What is stuck?")
    panel.get_by_role("button", name="New", exact=True).click()
    expect(panel.locator("[data-chat-ask]")).to_have_count(0)
    page.keyboard.press("Escape")
    expect(panel).to_have_count(0)

    step("chat: every page's header ends in the Chat button at its top right, and the Overview has no standup button")
    for path, title in (("/flowlines", "Flow line"), ("/roadmap", "Roadmap"), ("/overview", "Overview"),
                        ("/ai?tab=agents", "Agents")):
        page.goto(f"{BASE}{path}")
        settle(page, re.escape(path), title)
        expect(launcher).to_be_visible()
        spot = launcher.bounding_box()
        assert 1280 - spot["x"] - spot["width"] <= 32 and spot["y"] < 64, f"on {path} the Chat button is at {spot}"
    page.goto(f"{BASE}/overview")
    settle(page, "/overview", "Overview")
    expect(page.get_by_role("button", name="Write today's standup")).to_have_count(0)
    launcher.click()
    expect(panel).to_be_visible()
    assert len(started) == 1, f"opening the chat sent {started[1:]}"
    # Another page's button finds the chat open and is pressed too.
    page.get_by_role("navigation", name="Pages").get_by_role("link", name="Agents", exact=True).click()
    page.wait_for_url("**/ai**")
    expect(launcher).to_have_attribute("aria-pressed", "true")
    panel.get_by_role("button", name="Close the chat", exact=True).click()

    # Settings is a window with no Chat button of its own: ⌘/ there opens the
    # chat as a sheet over it, even where the chat would dock.
    step("chat: inside Settings ⌘/ opens the chat as a sheet over the window")
    page.keyboard.press("ControlOrMeta+,")
    window = page.locator("[data-settings=window]")
    expect(window).to_be_visible()
    expect(window.locator("[data-chat-launcher]")).to_have_count(0)
    page.keyboard.press("ControlOrMeta+/")
    over = page.locator("[data-chat-panel=sheet]")
    expect(over).to_be_visible()
    expect(page.locator("[data-chat-panel=docked]")).to_have_count(0)
    expect(window).to_be_visible()
    over.get_by_role("button", name="Close the chat", exact=True).click()
    expect(over).to_have_count(0)
    expect(window).to_be_visible()
    page.keyboard.press("Escape")
    expect(window).to_have_count(0)
    expect(page.locator("[data-chat-panel]")).to_have_count(0)

    step("chat: on a phone the Chat tab opens it as a full-height sheet")
    page.set_viewport_size({"width": 390, "height": 844})
    page.goto(f"{BASE}/board")
    settle(page, "/board", "Board")
    expect(launcher).to_be_hidden()
    page.locator("[data-chat-trigger]").filter(visible=True).first.click()
    sheet = page.locator("[data-chat-panel=sheet]")
    expect(sheet).to_be_visible()
    page.wait_for_timeout(500)
    room = sheet.bounding_box()
    assert round(room["width"]) == 390 and round(room["height"]) == 844, f"the chat sheet is {room}"
    expect(sheet.locator("[data-chat-input]")).to_be_visible()
    sheet.get_by_role("button", name="Close the chat", exact=True).click()
    expect(sheet).to_have_count(0)
    page.set_viewport_size({"width": 1280, "height": 900})
    page.unroute_all(behavior="wait")

def coding_run_once(page, task_id: str) -> None:
    # CI has no sandbox for a coding agent, so the run and its events are this
    # step's. Everything else is real.
    step("ai: a coding run shows its plan, steps and messages as they arrive")
    run = stood_run(task_id, status="running", finished_at="", seq=4)

    def event(seq: int, kind: str, **more) -> dict:
        return {"seq": seq, "first_seq": seq, "attempt": 1, "kind": kind, "ref": f"e{seq}", "tool": "", "status": "",
                "title": "", "path": "", "body": "", "at": "2026-12-17T08:00:00Z", **more}

    plan = json.dumps([{"text": "Read the parser", "status": "completed"},
                       {"text": "Say what is missing", "status": "in_progress"}])
    events = [event(1, "plan", body=plan),
              event(2, "step", tool="read", status="completed", title="Read src/parser.py"),
              event(3, "message", body="The parser has **no test**."),
              event(4, "message", body="w" * 600 + "\n\n| File | Why |\n| --- | --- |\n| `" + "src/" * 60 + "` | it is long |")]
    asked: list[int] = []
    stopped: list[str] = []

    def answer_runs(route) -> None:
        answer_with([dict(run)])(route)

    def answer_events(route) -> None:
        after = route.request.post_data_json["fields"]["after"]
        asked.append(after)
        new = [e for e in events if e["seq"] > after]
        real = route.fetch()
        data = real.json()
        data["data"]["reports"] = [{"rows": new, "last_seq": new[-1]["seq"] if new else after, "has_more": False}]
        route.fulfill(response=real, json=data)

    def answer_cancel(route) -> None:
        stopped.append(route.request.post_data_json["fields"]["run_id"])
        run.update({"status": "cancelled", "error": "Stopped by a person.", "finished_at": "2026-12-17T08:01:00Z"})
        route.continue_()

    page.route("**/ListRuns", answer_runs)
    page.route("**/ListRunEvents", answer_events)
    page.route("**/CancelRun", answer_cancel)
    page.goto(f"{BASE}/board?task={task_id}")
    settle(page, "/board", "Board")
    card = page.get_by_role("region", name="AI runs").locator("[data-run]")
    head = card.get_by_role("button", name="Coding run")
    expect(head).to_contain_text("Working")
    expect(head).to_have_attribute("aria-expanded", "false")
    assert not asked, f"a closed card read its events, after {asked}"
    head.press("Enter")
    expect(head).to_have_attribute("aria-expanded", "true")
    expect(card.get_by_text("1 of 2 done", exact=True)).to_be_visible()
    expect(card.locator("[data-plan='in_progress']")).to_contain_text("Say what is missing")
    expect(card.locator("[data-moment='step']")).to_contain_text("Read src/parser.py")
    expect(card.locator("[data-moment='message'] strong")).to_have_text("no test")
    # A word with no break in it, or a wide table, once pushed the card past the sheet's edge.
    past = card.evaluate("""el => {
        let room = el.parentElement;
        while (!/auto|scroll/.test(getComputedStyle(room).overflowY)) room = room.parentElement;
        return [room.scrollWidth - room.clientWidth,
                Math.round(el.getBoundingClientRect().right - room.getBoundingClientRect().right)];
    }""")
    assert past[0] <= 0 and past[1] < 0, f"the run's card runs past the sheet: {past}"

    step("ai: the run's next step arrives on its own, and Cancel stops it")
    events.append(event(5, "step", tool="execute", status="failed", title="npm test"))
    run["seq"] = 5
    expect(card.locator("[data-step-status='failed']")).to_contain_text("npm test", timeout=20_000)
    assert asked == [0, 4], f"the events were read after {asked}, expected only what was new"
    card.get_by_role("button", name="Cancel").click()
    expect(head).to_contain_text("Cancelled")
    expect(card.get_by_role("button", name="Retry")).to_be_visible()
    assert len(stopped) == 1 and stopped[0], f"Cancel named {stopped}"
    # The sheet can still be reading the run. Playwright passes a held request on
    # when its last route goes, and the answer that comes late then fails the gate.
    page.unroute_all(behavior="wait")


def coding_ask_once(page, task_id: str) -> None:
    # Item 17 (#230): a run that waits on a person shows the ask in its card, open or
    # closed, and answers it. CI's server has no sandbox, so the run, AnswerPermission's
    # reply and the events are this step's.
    step("ai: a waiting run shows its ask in the closed card, and the row says Asking")
    old, new = "    return sum(values)", "    return sum(values, 0.0)  # " + "x" * 400
    ask = {"ref": "call_1", "tool": "edit", "title": "Edit src/calc.py", "answer": "", "asked_at": "",
           "body": f"--- src/calc.py\n+++ src/calc.py\n-{old}\n+{new}",
           "options": [{"id": "allow-once", "name": "Yes", "kind": "allow_once"},
                       {"id": "reject", "name": "No", "kind": "reject_once"}]}
    run = stood_run(task_id, status="waiting", finished_at="", seq=2, may_edit=True, ask=ask,
                    ask_until="2099-12-17T08:30:00Z")
    sent: list = []
    settled = {"seq": 3, "first_seq": 2, "attempt": 1, "kind": "step", "ref": "call_1", "tool": "edit",
               "status": "completed", "title": "Edit src/calc.py", "path": "", "body": "Allowed: a person said yes.",
               "at": "2026-12-17T08:01:00Z"}

    def answer_ask(route) -> None:
        asked = route.request.post_data_json["fields"]
        sent.append((asked["run_id"], asked["ref"], asked["option"]))
        run["ask"] = {**ask, "answer": asked["option"]}
        answer_with({"ok": True, "run": dict(run)})(route)

    def answer_events(route) -> None:
        after = route.request.post_data_json["fields"]["after"]
        new = [settled] if after < settled["seq"] else []
        real = route.fetch()
        data = real.json()
        data["data"]["reports"] = [{"rows": new, "last_seq": max(after, settled["seq"]), "has_more": False}]
        route.fulfill(response=real, json=data)

    def waiting_row(route) -> None:
        real = route.fetch()
        data = real.json()

        def mark(node) -> None:
            if isinstance(node, dict):
                if node.get("id") == task_id:
                    node.update({"ai_state": "waiting" if run["status"] == "waiting" else "coding"})
                for value in node.values():
                    mark(value)
            elif isinstance(node, list):
                for value in node:
                    mark(value)
        mark(data)
        route.fulfill(response=real, json=data)

    page.route("**/ListRuns", lambda route: answer_with([dict(run)])(route))
    page.route("**/AnswerPermission", answer_ask)
    page.route("**/ListRunEvents", answer_events)
    page.route("**/BoardSnapshot", waiting_row)
    page.goto(f"{BASE}/board?task={task_id}")
    settle(page, "/board", "Board")
    expect(page.locator(f"[data-task-row='{task_id}'] .ai-chip").filter(visible=True)).to_have_text("Asking")
    card = page.get_by_role("region", name="AI runs").locator("[data-run]")
    head = card.get_by_role("button", name="Coding run")
    expect(head).to_contain_text("Asking")
    expect(head).to_have_attribute("aria-expanded", "false")
    expect(card).to_contain_text("If nobody answers by")
    held = card.locator("[data-ask]")
    expect(held).to_contain_text("Edit src/calc.py")
    expect(held.locator("[data-diff='file']")).to_have_text("src/calc.py")
    expect(held.locator("[data-diff='del']")).to_contain_text("return sum(values)")
    expect(held.locator("[data-diff='add']")).to_contain_text("sum(values, 0.0)")
    options = held.get_by_role("group", name="Answer the agent").get_by_role("button")
    expect(options).to_have_text(["Allow once", "Refuse"])
    past = card.evaluate("""el => {
        let room = el.parentElement;
        while (!/auto|scroll/.test(getComputedStyle(room).overflowY)) room = room.parentElement;
        return [room.scrollWidth - room.clientWidth,
                Math.round(el.getBoundingClientRect().right - room.getBoundingClientRect().right)];
    }""")
    assert past[0] <= 0 and past[1] < 0, f"a long line in the diff pushes the card past the sheet: {past}"

    step("ai: the ask is answered by keyboard, and the settled step says how it ended")
    head.focus()
    page.keyboard.press("Tab")
    expect(held.get_by_role("region", name="The change")).to_be_focused()
    page.keyboard.press("Tab")
    expect(options.first).to_be_focused()
    page.keyboard.press("Enter")
    chosen = held.get_by_text("Answered: Allow once.", exact=True)
    expect(chosen).to_be_visible()
    expect(chosen).to_be_focused()
    assert sent == [(run["id"], "call_1", "allow-once")], f"AnswerPermission was sent {sent}"
    expect(head).to_contain_text("Answered")
    run.update({"status": "running", "seq": 3, "ask": {**ask, "ref": "", "options": [], "body": "", "title": ""}})
    expect(held).to_have_count(0, timeout=15_000)
    expect(head).to_be_focused()
    expect(card).to_contain_text("Working in stub-org/ai-repo. It may change files there.")
    head.press("Enter")
    expect(card.locator("[data-moment='step']")).to_contain_text("Allowed: a person said yes.")

    step("ai: the push waits on an ask of its own words, and the done run names its pull request")
    ask = {"ref": "push", "tool": "push", "answer": "", "asked_at": "",
           "title": "Push 1 changed file to flowline/task-1a2b3c4d-1 and open a pull request",
           "body": "--- src/calc.py\n+++ src/calc.py\n@@ -1 +1 @@\n-x = 1\n+x = 2",
           "options": [{"id": "push", "name": "Push and open a pull request", "kind": "allow_once"},
                       {"id": "keep", "name": "Do not push", "kind": "reject_once"}]}
    run.update({"status": "waiting", "seq": 4, "ask": dict(ask)})
    held = card.locator("[data-ask='push']")
    expect(held).to_contain_text(ask["title"], timeout=15_000)
    options = held.get_by_role("group", name="Answer the agent").get_by_role("button")
    expect(options).to_have_text(["Push and open a pull request", "Do not push"])
    options.first.click()
    expect(held.get_by_text("Answered: Push and open a pull request.", exact=True)).to_be_visible()
    assert sent[-1] == (run["id"], "push", "push"), f"AnswerPermission was sent {sent}"
    run.update({"status": "done", "seq": 5, "pushed": True, "pr_number": 12,
                "ask": {**ask, "ref": "", "options": [], "body": "", "title": ""}})
    expect(card).to_contain_text("Opened pull request #12 in stub-org/ai-repo.", timeout=15_000)
    page.unroute_all(behavior="wait")


def ai_run_once(page) -> None:
    # The task sheet's AI runs, on a real task. CI's server has no sandbox host,
    # so no coding agent saves there and every run here is stood in (#195: the
    # review runs that were real here are gone).
    step("ai: the flow line repeats no agent on its steps, and a step's panel names the one that runs there")
    steps = {st["name"]: st for st in api(page, "GetFlowLine", {"with_counts": False})}
    first = (api(page, "ListProjects", {}) or [{}])[0]
    made = api(page, "CreateTask", {"title": "Built by AI", "project_id": first.get("__jid", ""),
                                    "step_id": steps[WORK]["id"]})

    def marked(route) -> None:
        real = route.fetch()
        data = real.json()
        fields = data["data"].get("fields") or {}
        for st in (fields if "reports" in fields else data["data"])["reports"][0]:
            if st.get("id") == steps[WORK]["id"]:
                st["ai"] = ["Builder"]
        route.fulfill(response=real, json=data)

    page.route("**/GetFlowLine", marked)
    page.goto(f"{BASE}/flowlines")
    settle(page, "/flowlines", "Flow line")
    at = page.locator(f"[data-step='{steps[WORK]['id']}']")
    expect(at).to_be_visible()
    expect(page.get_by_text("Builder", exact=True)).to_have_count(0)
    at.click()
    named = page.get_by_role("region", name="AI on this step", exact=True)
    expect(named).to_contain_text("Builder")
    assert page.evaluate(DASHED, "[aria-label='AI on this step']") == [], "an agent at rest is drawn dashed"
    page.unroute_all(behavior="wait")
    # Wide enough that the list keeps its AI column beside the docked sheet.
    page.set_viewport_size({"width": 1600, "height": 900})
    role_chip_working_once(page, made["id"])
    ai_chip_catches_up(page, made["id"])
    coding_run_once(page, made["id"])
    coding_ask_once(page, made["id"])
    page.set_viewport_size({"width": 1280, "height": 900})

    step("ai: the AI page lists a run with its task")
    line = {**stood_run(made["id"]), "task_title": "Built by AI", "project_name": first.get("name", "")}

    def listed(route) -> None:
        real = route.fetch()
        data = real.json()
        fields = data["data"].get("fields") or {}
        (fields if "reports" in fields else data["data"])["reports"][0]["rows"] = [line]
        route.fulfill(response=real, json=data)

    page.route("**/ListAgentRuns", listed)
    page.goto(f"{BASE}/ai?tab=runs")
    expect(page.get_by_role("link", name="Built by AI", exact=True)).to_be_visible()
    expect(page.get_by_text("Coding run in stub-org/ai-repo", exact=False)).to_be_visible()
    page.unroute_all(behavior="wait")


def flow_roles_once(page) -> None:
    # The header once counted the roles that own a step and the key under the
    # diagram every role, both as a bare number of roles. The header says how
    # many of the workspace's roles own a step, so the two agree.
    step("flow line: the header says how many of the workspace's roles own a step")
    # The seeded line's four roles own every step, and no role can be added (#193).
    names = [r["name"] for r in api(page, "ListRoles", {})]
    owners = {st["owner"] for st in api(page, "GetFlowLine", {"with_counts": False})}
    owning = sum(1 for name in names if name in owners)
    assert owning == len(names) == 4, f"{owning} of {len(names)} roles own a step, expected the four seeded ones"
    said = f"{owning} of {len(names)} roles {'owns' if owning == 1 else 'own'} a step"
    page.goto(f"{BASE}/flowlines")
    settle(page, "/flowlines", "Flow line")
    expect(page.get_by_text(said, exact=False).first).to_be_visible()


FLOW_SHAPE = """() => {
  const view = document.querySelector('[data-canvas=flow]');
  const box = (el) => { const r = el.getBoundingClientRect(); return [r.left, r.top, r.right, r.bottom]; };
  const nodes = [...view.querySelectorAll('[data-step]')].map((el) => {
    const name = el.querySelector('[data-name]'), mark = box(el.querySelector('button > svg'));
    return { name: name.textContent, box: box(el), cut: name.scrollWidth > name.clientWidth + 0.5,
             x: (mark[0] + mark[2]) / 2, y: (mark[1] + mark[3]) / 2,
             core: [mark[0] + 7, mark[1] + 7, mark[2] - 7, mark[3] - 7],
             words: [...el.querySelectorAll('button > span')].map(box) };
  });
  const wires = [...view.querySelectorAll('[data-wire]')].map((g) => ({ key: g.dataset.wire, path: g.querySelector('path') }));
  // How far a wire comes to a box: 0 where it runs through it.
  const reach = (path, b) => {
    if (!path) return Infinity;
    const m = path.getScreenCTM(), length = path.getTotalLength();
    let best = Infinity;
    for (let i = 0; i <= 80; i++) {
      const q = path.getPointAtLength(length * i / 80);
      const x = q.x * m.a + q.y * m.c + m.e, y = q.x * m.b + q.y * m.d + m.f;
      best = Math.min(best, Math.hypot(Math.max(b[0] - x, 0, x - b[2]), Math.max(b[1] - y, 0, y - b[3])));
    }
    return best;
  };
  const chips = [...view.querySelectorAll('[data-chip=label]')].map((el) => {
    const key = el.dataset.for, b = box(el);
    const own = reach((wires.find((w) => w.key === key) || {}).path, b);
    const other = Math.min(Infinity, ...wires.filter((w) => w.key !== key).map((w) => reach(w.path, b)));
    return { text: el.textContent, box: b, own, other, more: el.dataset.more === 'yes' };
  });
  const panel = document.querySelector('[data-panel=step-tasks]');
  const fade = view.querySelector('[data-more]');
  return { frame: box(view), nodes, chips, panel: panel ? box(panel) : null, more: fade ? fade.dataset.more : '',
           dashed: [...view.querySelectorAll('path')].filter((p) => getComputedStyle(p).strokeDasharray !== 'none').length };
}"""


def flow_fit_once(page) -> None:
    # The line once fitted 24 px from its frame and kept its zoom when the
    # frame changed, a label sat beside its arrow with three facts on it, and
    # an open step covered the steps under it (#80). The steps zig-zagged over
    # the canvas, send-backs were dashed and two labels touched (R18, R10):
    # it is one line in the board's order now, a side step hung under the step
    # it leaves, every other arrow an arc with its label at the top.
    step("flow line: one line in the board's order, each label on its arrow, and a step opened beside it")
    page.set_viewport_size({"width": 1440, "height": 900})
    page.goto(f"{BASE}/flowlines")
    settle(page, "/flowlines", "Flow line")
    canvas = page.locator("[data-canvas=flow]")
    expect(canvas.locator("[data-chip=label]").first).to_be_visible()
    page.wait_for_timeout(600)

    def inside(shape: dict, room: float) -> list[str]:
        left, top, right, bottom = shape["frame"]
        return [n["name"] for n in shape["nodes"]
                if n["box"][0] < left + room or n["box"][1] < top + room
                or n["box"][2] > right - room or n["box"][3] > bottom - room]

    def meets(a: list, b: list, gap: float = 0) -> bool:
        return a[0] < b[2] + gap and b[0] < a[2] + gap and a[1] < b[3] + gap and b[1] < a[3] + gap

    shape = page.evaluate(FLOW_SHAPE)
    assert shape["frame"][2] - shape["frame"][0] >= 1000, f"the canvas is {shape['frame']}: is the chat open?"
    assert not inside(shape, 44), f"{inside(shape, 44)} sit under 44 px from the frame"
    assert not [n["name"] for n in shape["nodes"] if n["cut"]], f"a station's name is cut: {shape['nodes']}"
    assert shape["dashed"] == 0, f"{shape['dashed']} dashed paths on the line: a dashed edge is AI's alone (#90)"

    # The board's order (canvas x, then sort_order) left to right on one line;
    # a side step (every arrow in from one step, every arrow out back to it)
    # hangs under that step instead.
    steps = api(page, "GetFlowLine", {"with_counts": False})
    order = [st["name"] for st in sorted(sorted(steps, key=lambda st: st["sort_order"]), key=lambda st: st["x"])]
    line_y = min(n["y"] for n in shape["nodes"])
    on_line = [n for n in shape["nodes"] if abs(n["y"] - line_y) < 1]
    below = {n["name"]: n for n in shape["nodes"] if n["y"] > line_y + 40}
    assert len(on_line) + len(below) == len(shape["nodes"]), f"a station is off the line: {shape['nodes']}"
    drawn = [n["name"] for n in sorted(on_line, key=lambda n: n["x"])]
    assert drawn == [name for name in order if name not in below], f"the line reads {drawn}, the board {order}"
    assert list(below) == ["Design"], f"the side steps are {list(below)}, expected Design under Building"
    host = next(n for n in on_line if n["name"] == "Building")
    assert abs(below["Design"]["x"] - host["x"]) < 2, "Design does not hang under Building"

    assert shape["chips"], "the line shows no label"
    for chip in shape["chips"]:
        assert chip["own"] <= 12 and chip["own"] < chip["other"], f"the label {chip['text']!r} is off its own arrow: {chip}"
        assert " · " not in chip["text"], f"the label {chip['text']!r} carries more than the arrow's name"
        for other in shape["chips"]:
            assert other is chip or not meets(chip["box"], other["box"], 2), f"{chip['text']!r} touches {other['text']!r}"
        for n in shape["nodes"]:
            for b in [n["core"], *n["words"]]:
                assert not meets(chip["box"], b), f"the label {chip['text']!r} sits on {n['name']}"

    # What the label used to carry is in its card, by mouse and by keyboard.
    chip = canvas.locator("[data-chip=label][data-more=yes]").filter(has_text="changes requested")
    card = page.locator("[data-card=arrow]")
    chip.hover()
    expect(card).to_contain_text("moves when a review requests changes.")
    page.mouse.move(8, 8)
    expect(card).to_have_count(0)
    page.get_by_role("button", name="Lanes", exact=True).focus()
    for _ in range(60):
        page.keyboard.press("Tab")
        if page.evaluate("() => document.activeElement.dataset.chip === 'label'"
                         " && document.activeElement.textContent.includes('changes requested')"):
            break
    # The labels tabbed past leave their cards closing behind this one.
    expect(page.locator("[data-card=arrow][data-state=open]")).to_contain_text("moves when a review requests changes.")
    page.keyboard.press("Escape")
    expect(card).to_have_count(0)

    # An open step takes its room beside the line and stays in view: a line
    # wider than what is left pans sideways (it keeps its text size) and fades
    # the side that holds more.
    canvas.locator(f"[data-step] button[aria-label^='{WORK},']").click()
    expect(page.locator("[data-dock=step] [data-panel=step-tasks]")).to_be_visible()
    page.wait_for_timeout(600)
    shape = page.evaluate(FLOW_SHAPE)
    assert shape["panel"][0] >= shape["frame"][2] - 1, f"the step panel {shape['panel']} covers the canvas {shape['frame']}"
    opened = next(n for n in shape["nodes"] if n["name"] == WORK)
    assert not [name for name in inside({**shape, "nodes": [opened]}, 12)], f"{WORK} is out of the canvas beside the panel"
    if inside(shape, 0):
        assert shape["more"], f"{inside(shape, 0)} are cut by the frame with no fade to say so"
    canvas.locator(f"[data-step] button[aria-label^='{WORK},']").click()
    expect(page.locator("[data-panel=step-tasks]")).to_have_count(0)


def flow_view_only_once(page) -> None:
    # #192: the line is given. The page offers no way to change it, and a step
    # still opens its work, and a row the task sheet.
    step("flow line: set by Flowline, nothing to edit, and a step opens its work")
    page.goto(f"{BASE}/flowlines")
    settle(page, "/flowlines", "Flow line")
    expect(page.locator("[data-set-by=flowline]")).to_have_text("Set by Flowline")
    # R9: a lock and plain text, not a box beside real toggles.
    boxed = page.locator("[data-set-by=flowline]").evaluate(
        "el => { const c = getComputedStyle(el); return parseFloat(c.borderTopWidth) + parseFloat(c.borderLeftWidth)"
        " + (c.backgroundColor === 'rgba(0, 0, 0, 0)' ? 0 : 1); }")
    assert boxed == 0, "Set by Flowline is drawn as a box"
    expect(page.locator("[data-set-by=flowline] svg")).to_have_count(1)
    # R10: dashes are AI's (#90), in the lanes as on the line.
    page.get_by_role("button", name="Lanes", exact=True).click()
    expect(page.locator("[data-canvas=flow][data-view=lanes]")).to_be_visible()
    dashed = page.evaluate("() => [...document.querySelectorAll('[data-canvas=flow] path')]"
                           ".filter((p) => getComputedStyle(p).strokeDasharray !== 'none').length")
    assert dashed == 0, f"the lanes draw {dashed} dashed paths"
    page.get_by_role("button", name="Flow", exact=True).click()
    expect(page.locator("[data-canvas=flow][data-view=line]")).to_be_visible()
    main = page.locator("main")
    for word in ("Edit", "Add step", "Templates", "Tidy", "Edit step"):
        expect(main.get_by_role("button", name=word, exact=True)).to_have_count(0)
    steps = {st["name"]: st for st in api(page, "GetFlowLine", {"with_counts": False})}
    page.locator(f"[data-canvas=flow] [data-step='{steps[WORK]['id']}'] button").first.click()
    panel = page.locator("[data-panel=step-tasks]")
    expect(panel).to_be_visible()
    expect(panel.get_by_role("button", name="Edit step", exact=True)).to_have_count(0)
    # R18: Open on Board is in the panel's head beside close, the description
    # reads as a sentence, and what a task needs to enter is in the settings.
    head = panel.locator("h2").locator("..")
    expect(head.get_by_role("link", name="Open on Board", exact=True)).to_be_visible()
    expect(head.get_by_role("button", name="Close", exact=True)).to_be_visible()
    said = panel.locator("p").first.inner_text()
    assert said[:1].isupper() and said.rstrip().endswith((".", "?", "!")), f"the step's description {said!r} is no sentence"
    expect(panel.get_by_text("To enter", exact=True)).to_be_visible()
    row = panel.get_by_role("button", name=re.compile("Built by AI"))
    expect(row).to_be_visible()
    row.click()
    sheet = page.locator("[role=dialog][data-state=open]")
    expect(sheet).to_be_visible()
    expect(sheet.get_by_label("Title", exact=True)).to_have_value("Built by AI")
    page.keyboard.press("Escape")
    expect(sheet).to_be_hidden()


def role_names_once(page) -> None:
    # #193: the roles are Flowline's. Settings › Flow line & roles lists each
    # with the steps it owns under a "Set by Flowline" chip, and offers no way to
    # add, rename or delete one. People's old address opens General.
    step("roles: Settings › Flow line & roles is read only, each role beside the steps it owns")
    window = settings_at(page, "roles")
    expect(window.get_by_role("heading", name="Flow line & roles", exact=True)).to_be_visible()
    section = window.locator("#section-roles")
    expect(section.locator("[data-set-by=flowline]")).to_have_text("Set by Flowline")
    rows = section.locator("[data-role]")
    expect(rows).to_have_count(4)
    owns = {"Product Engineer": ["Ready", "In review"], "Model Pilot Engineer": ["Building"],
            "Architect": ["Design"], "Model Oversight Engineer": ["Final check", "Done"]}
    for name, steps in owns.items():
        row = section.locator(f"[data-role='{name}'] [data-owns]")
        for st in steps:
            expect(row.get_by_text(st, exact=True)).to_be_visible()
    controls = section.evaluate("""el => [...el.querySelectorAll('button, input, [role=menuitem]')]
        .filter(e => e.checkVisibility() && !e.closest('[data-chat-launcher]')).map(e => (e.getAttribute('aria-label') || e.innerText).trim())""")
    assert not controls, f"the Roles section offers controls: {controls}"

    step("roles: People is gone, and its old address opens General")
    expect(window.locator("[data-settings-item=people]")).to_have_count(0)
    window = settings_at(page, "people")
    expect(window.locator("#section-general")).to_be_visible()
    expect(page.locator("#section-people")).to_have_count(0)
    page.keyboard.press("Escape")
    expect(window).to_have_count(0)


# What the roadmap draws: its week labels, each bar with the weeks it lies in,
# any faces and its words, and what is on top where today's line crosses it;
# the colours of today's pill and line, and each step's header.
ROADMAP = """() => {
    const seen = e => e.getClientRects().length > 0;
    const box = e => e.getBoundingClientRect();
    const head = [...document.querySelectorAll('[data-roadmap-label]')].filter(seen)[0];
    const weeks = [...head.nextElementSibling.children];
    const rows = [...document.querySelectorAll('[data-task-card]')].filter(seen);
    const hit = document.head.appendChild(document.createElement('style'));
    hit.textContent = '[data-task-card] * { pointer-events: auto !important }';
    const bars = rows.map(row => {
        const bar = row.querySelector('[data-roadmap-bar]');
        if (!bar) return null;
        bar.scrollIntoView({block: 'center', behavior: 'instant'});
        const b = box(bar), line = [...row.lastElementChild.children].find(e => box(e).width < 3);
        const x = line ? box(line).left + box(line).width / 2 : 0;
        const crossed = x > b.left + 1 && x < b.right - 1;
        return {title: row.innerText.split('\\n')[0], tone: bar.dataset.roadmapBar, tip: row.title,
                weeks: weeks.map((w, i) => i).filter(i => b.left < box(weeks[i]).right - 1 && b.right > box(weeks[i]).left + 1),
                inside: b.left >= box(weeks[0]).left - 1 && b.right <= box(weeks.at(-1)).right + 1,
                faces: [...bar.querySelectorAll('[role=img]')].filter(seen).map(e => e.getAttribute('aria-label')),
                crossed, over: crossed ? !!document.elementFromPoint(x, b.top + b.height / 2).closest('[data-roadmap-bar]') : null,
                solid: !/rgba\\(.*, 0?\\.?\\d+\\)$/.test(getComputedStyle(bar).backgroundColor),
                words: (bar.querySelector('[data-bar-text]') || {}).textContent || '', fit: bar.dataset.fit || 'in',
                image: getComputedStyle(bar).backgroundImage, line: line ? getComputedStyle(line).backgroundColor : null};
    });
    hit.remove();
    const probe = document.body.appendChild(document.createElement('span'));
    probe.style.color = 'var(--text-primary)';
    const ink = getComputedStyle(probe).color;
    probe.remove();
    const pill = document.querySelector('[data-roadmap-today]');
    const heads = [...document.querySelectorAll('[role=group][data-step]')].filter(seen).map(g => g.firstElementChild);
    return {labels: weeks.map(e => e.innerText.trim()), bars, ink, pill: pill ? getComputedStyle(pill).backgroundColor : null,
            card: getComputedStyle(head.closest('.surface')).backgroundColor,
            heads: heads.map(h => ({fill: getComputedStyle(h).backgroundColor,
                                    size: getComputedStyle(h.querySelector('.section-title')).fontSize}))};
}"""


def roadmap_fit_once(page) -> None:
    # Issue #79: the roadmap always drew twelve weeks, so three weeks of work
    # left nine columns blank and cut every name on a bar to a few letters.
    step("roadmap: opens on the weeks that hold its work, with at most a spare week at either end")
    project = (api(page, "ListProjects", {}) or [{}])[0].get("__jid", "")
    today = date.fromisoformat(page.evaluate("() => new Date().toLocaleDateString('en-CA')"))
    work = {"Starts the roadmap": (-30, -24), "Crosses today": (-5, 5), "Ends the roadmap": (9, 16)}
    made = [api(page, "CreateTask", {"title": title, "project_id": project, "status": "In Progress",
                                     "start_date": (today + timedelta(days=a)).isoformat(),
                                     "due_date": (today + timedelta(days=b)).isoformat()})["id"]
            for title, (a, b) in work.items()]
    first = today - timedelta(days=31)
    first -= timedelta(days=first.weekday())
    last = today + timedelta(days=17)
    last += timedelta(days=6 - last.weekday())
    weeks = ((last - first).days + 1) // 7

    def opened() -> dict:
        expect(page.get_by_text("Crosses today", exact=True).filter(visible=True).first).to_be_visible()
        expect(page.locator("main [aria-busy=true]")).to_have_count(0)
        return page.evaluate(ROADMAP)

    page.goto(f"{BASE}/roadmap")
    drawn = opened()
    assert len(drawn["labels"]) == weeks, f"the work needs {weeks} weeks and the roadmap draws {len(drawn['labels'])}"
    start = f"{first.strftime('%b')} {first.day}"
    assert drawn["labels"][0] == start, f"the roadmap starts on {drawn['labels'][0]}, its work on {start}"
    bars = {bar["title"]: bar for bar in drawn["bars"]}
    before, after = bars["Starts the roadmap"]["weeks"][0], weeks - 1 - bars["Ends the roadmap"]["weeks"][-1]
    assert before <= 1 and after <= 1, f"{before} blank weeks before the work and {after} after it"
    assert all(bar["inside"] for bar in drawn["bars"]), f"a bar leaves the weeks: {drawn['bars']}"

    step("roadmap: a bar shows no person, its tooltip names its dates, and today is named once, behind the bars")
    held = bars["Crosses today"]
    assert all(bar["faces"] == [] for bar in drawn["bars"]), f"a bar shows a face: {drawn['bars']}"
    assert all(bar["tip"].startswith(bar["title"] + ": ") and "assigned" not in bar["tip"] for bar in drawn["bars"]), (
        f"a bar's tooltip is not its dates: {drawn['bars']}")
    assert bars["Starts the roadmap"]["tone"] == "late" and "overdue" in bars["Starts the roadmap"]["tip"], f"{bars}"
    assert drawn["labels"].count("Today") == 1, f"today is named {drawn['labels'].count('Today')} times"
    assert held["crossed"] and held["over"] and held["solid"], f"today's line shows through a bar: {held}"

    # R15 and R1: a bar said nothing, so the eye crossed the page from a title
    # to its bar; done looked like open; an overdue bar was outlined red as a
    # whole, beside an accent Today and an accent line.
    step("roadmap: each bar carries its title, a late one is hatched past its due date, Today is ink, a step is a hairline and its name")
    assert all(bar["words"].startswith(bar["title"]) for bar in drawn["bars"]), (
        f"a bar does not carry its title: {[(b['title'], b['words']) for b in drawn['bars']]}")
    assert held["fit"] == "in", f"a short title is not inside its bar: {held}"
    late = bars["Starts the roadmap"]
    assert re.search(r" · \d+ days late$", late["words"]), f"the late bar says {late['words']!r}"
    assert drawn["labels"].index("Today") in late["weeks"], f"the late bar stops before today: {late['weeks']}"
    assert "repeating-linear-gradient" in late["image"] and late["image"].startswith("linear-gradient"), (
        f"the late bar is not hatched past its due date: {late['image']}")
    assert drawn["pill"] == drawn["ink"] and held["line"] == drawn["ink"], (
        f"today is drawn in {drawn['pill']} over a {held['line']} line, not ink {drawn['ink']}")
    assert drawn["heads"] and all(h["fill"] == drawn["card"] and h["size"] == "17px" for h in drawn["heads"]), (
        f"a step's header is not a hairline and a 17 px name on the card: {drawn['heads']}")

    step("roadmap: 4, 8 and 12 weeks beside Today, and an empty window offers the fit again")
    sizes = page.get_by_role("group", name="How many weeks")
    fit = sizes.get_by_role("button", name="Fit to the scheduled work")
    expect(fit).to_have_attribute("aria-pressed", "true")
    for count in (4, 8, 12):
        size = sizes.get_by_role("button", name=f"{count}w, {count} weeks", exact=True)
        size.click()
        expect(size).to_have_attribute("aria-pressed", "true")
        expect(fit).to_have_attribute("aria-pressed", "false")
        labels = opened()["labels"]
        assert len(labels) == count and "Today" in labels, f"{count} weeks draws {labels}"
    again = page.get_by_role("button", name="Fit to the work", exact=True)
    for _ in range(4):
        page.get_by_role("button", name="Later weeks").click()
    expect(again).to_be_visible()
    expect(page.locator("main .toolbar")).to_contain_text("outside these weeks")
    again.click()
    expect(fit).to_have_attribute("aria-pressed", "true")
    assert len(opened()["labels"]) == weeks, "Fit does not come back to the work"
    for task_id in made:
        api(page, "DeleteTask", {"task_id": task_id})


# What a phone's roadmap draws: each part with its tasks, the titles that are
# cut, each bar against its week, and anything that scrolls sideways.
AGENDA = """titles => {
    const seen = e => e.getClientRects().length > 0;
    const label = row => [...row.querySelectorAll('span')].filter(s => titles.includes(s.textContent)).pop();
    const mine = [...document.querySelectorAll('[data-task-card]')].filter(row => seen(row) && label(row));
    const cut = mine.map(label).filter(t => t.scrollWidth > t.clientWidth + 1 || t.scrollHeight > t.clientHeight + 1);
    const wide = [...document.querySelectorAll('main .surface')].filter(e => seen(e) && e.scrollWidth > e.clientWidth + 1);
    const parts = [...document.querySelectorAll('[data-agenda-week]')].filter(seen).map(part => ({
        name: part.getAttribute('aria-label'),
        rows: [...part.querySelectorAll('[data-task-card]')].filter(label).map(row => {
            const bar = row.querySelector('[data-roadmap-bar]'), week = row.querySelector('[data-week-bar]').getBoundingClientRect();
            const b = bar.getBoundingClientRect();
            return {title: label(row).textContent, facts: label(row).nextElementSibling.innerText, tone: bar.dataset.roadmapBar,
                    days: Math.round(b.width / week.width * 7), inside: b.left >= week.left - 1 && b.right <= week.right + 1};
        }),
    }));
    return {rows: mine.length, cut: cut.length, wide: wide.length, page: document.documentElement.scrollWidth - innerWidth, parts};
}"""


def roadmap_agenda_once(page) -> None:
    # Issue #100: a phone drew the week grid, which left a title about twelve
    # letters beside a bar a few letters wide. Under 640 px the weeks run down
    # the page, and a task is one row in the week it ends.
    step("roadmap, phone: the weeks run down the page, with whole titles, each task once and Past due first")
    project = (api(page, "ListProjects", {}) or [{}])[0].get("__jid", "")
    today = date.fromisoformat(page.evaluate("() => new Date().toLocaleDateString('en-CA')"))
    late, now, long = ("Late on the phone's roadmap, under a title twelve letters cannot say",
                       "Ends today on the phone's roadmap", "Runs five weeks and is listed in one of them")
    work = {late: (-12, -3), now: (-1, 0), long: (-9, 24)}
    made = {title: api(page, "CreateTask", {"title": title, "project_id": project, "status": "In Progress",
                                            "start_date": (today + timedelta(days=a)).isoformat(),
                                            "due_date": (today + timedelta(days=b)).isoformat()})["id"]
            for title, (a, b) in work.items()}
    page.set_viewport_size({"width": 390, "height": 844})
    page.goto(f"{BASE}/roadmap")
    expect(page.get_by_text(now, exact=True).filter(visible=True).first).to_be_visible()
    expect(page.locator("main [aria-busy=true]")).to_have_count(0)
    drawn = page.evaluate(AGENDA, list(work))
    assert drawn["cut"] == 0, f"{drawn['cut']} of {drawn['rows']} titles are cut on a phone"
    assert drawn["wide"] == 0 and drawn["page"] == 0, f"the phone's roadmap scrolls sideways: {drawn}"
    listed = {row["title"]: (part["name"], row) for part in drawn["parts"] for row in part["rows"]}
    assert drawn["rows"] == len(listed) == len(work), f"a task is not listed once: {drawn['parts']}"
    assert drawn["parts"][0]["name"].startswith("Past due"), f"the list opens with {drawn['parts'][0]['name']}"
    assert listed[late][0].startswith("Past due") and listed[late][1]["tone"] == "late", f"{listed[late]}"
    assert "3d overdue" in listed[late][1]["facts"], f"the late task says {listed[late][1]['facts']!r}"
    # A Monday holds one day of the two: the other is last week's, and the row says Until today.
    days, said = (2, "to today") if today.weekday() else (1, "Until today")
    assert listed[now][0].startswith("This week") and listed[now][1]["days"] == days, f"{listed[now]}"
    assert said in listed[now][1]["facts"], f"the task that ends today says {listed[now][1]['facts']!r}"
    end = today + timedelta(days=24)
    monday = end - timedelta(days=end.weekday())
    assert listed[long][0].startswith(f"{monday.strftime('%b')} {monday.day} to "), f"five weeks are listed under {listed[long][0]}"
    assert f"Until {end.strftime('%a')}, {end.strftime('%b')} {end.day}" in listed[long][1]["facts"], f"{listed[long][1]}"
    assert listed[long][1]["days"] == end.weekday() + 1, f"the bar in its last week is {listed[long][1]['days']} days long"
    assert all(row["inside"] for _, row in listed.values()), f"a bar leaves its week: {listed}"
    short = page.evaluate(SHORT_TARGETS, None)["short"]
    assert not short, f"controls on the phone's roadmap answer for less than 44 px: {short}"

    step("roadmap, phone: a row opens the task sheet, and a save keeps the start date")
    page.locator("[data-task-card]").filter(has_text=now).click()
    sheet = page.locator("[role=dialog][data-state=open]")
    expect(sheet.get_by_label("Title", exact=True)).to_have_value(now)
    sheet.get_by_label("Title", exact=True).fill(f"{now} still")
    sheet.get_by_role("button", name="Save", exact=True).click()
    expect(sheet).to_be_hidden()
    expect(page.get_by_text(f"{now} still", exact=True).filter(visible=True).first).to_be_visible()
    kept = api(page, "GetTask", {"task_id": made[now]})
    assert (kept["start_date"], kept["due_date"]) == ((today - timedelta(days=1)).isoformat(), today.isoformat()), \
        f"the save left the dates as {kept['start_date']} to {kept['due_date']}"

    step("roadmap, phone: the sizes choose the weeks listed, and from 640 px the grid is back")
    sizes = page.get_by_role("group", name="How many weeks")
    sizes.get_by_role("button", name="4w, 4 weeks", exact=True).click()
    later = page.locator("[data-agenda-week=later]")
    expect(later.locator("[data-task-card]")).to_have_text(re.compile(re.escape(long)))
    weeks = page.locator("[data-agenda-week]:not([data-agenda-week=late], [data-agenda-week=later])")
    assert 1 <= weeks.count() <= 4, f"four weeks list {weeks.count()} weeks"
    sizes.get_by_role("button", name="Fit to the scheduled work").click()
    expect(later).to_have_count(0)
    page.set_viewport_size({"width": 700, "height": 844})
    expect(page.locator("[data-roadmap-label]").filter(visible=True).first).to_be_visible()
    expect(page.locator("[data-roadmap-agenda]")).to_have_count(0)
    expect(page.locator("[data-task-card]").filter(has_text=long)).to_have_count(1)
    page.set_viewport_size({"width": 1280, "height": 900})
    for task_id in made.values():
        api(page, "DeleteTask", {"task_id": task_id})


def overview_worklist_once(page) -> None:
    # A task in a handoff step and a blocked one are rows of the snapshot's
    # review queue and blocked list. The page once typed both as dicts and
    # failed on the first row of either, while its heading still rendered.
    step("overview: loads with a task waiting on review and a blocked one, and lists both")
    # The seeded line has no blocked step (#192), so the blocked task is one with
    # no step, which keeps its status: the fallback old rows rely on.
    handoff = next(st for st in api(page, "GetFlowLine", {"with_counts": False})
                   if st["kind"] == "handoff" and not st["needs_pr"])
    first = (api(page, "ListProjects", {}) or [{}])[0]
    wanted = {"Waiting on review": ("Waits on a reviewer", handoff["id"]),
              "Blocked": ("Stuck on a vendor", "")}
    for title, step_id in wanted.values():
        made = api(page, "CreateTask", {"title": title, "project_id": first.get("__jid", ""),
                                        "status": "Blocked" if not step_id else "Backlog"})
        if step_id:
            landed = api(page, "MoveTask", {"task_id": made["id"], "step_id": step_id})
            assert landed.get("step_id") == step_id, f"{title}: the move reported {landed.get('refused')!r}"
        else:
            assert made.get("status") == "Blocked" and not made.get("step_id"), f"{title}: made {made!r}"
    page.goto(f"{BASE}/overview")
    settle(page, "/overview", "Overview")
    for label, (title, _) in wanted.items():
        group = page.get_by_role("group", name=label, exact=True)
        expect(group.get_by_text(title, exact=True)).to_be_visible()
    expect(page.get_by_text("Could not load the overview")).to_have_count(0)
    # #291 item 4: every handoff step's status is Review, so a Final check task
    # read "Final check · in review". The row names its step and nothing else.
    step("overview: a task waiting on review names its own step, and not \"in review\"")
    row = page.get_by_role("group", name="Waiting on review", exact=True).locator("li").filter(has_text=wanted["Waiting on review"][0])
    expect(row).to_contain_text(handoff["name"])
    expect(row).not_to_contain_text("in review")


def overview_figures_once(page) -> None:
    # A figure once stood alone: "6", with nothing to set it against. Each now
    # says how it moved on last week and draws its last eight weeks from the
    # weekly history the page already reads. Overdue has no history on the
    # server, so it draws no line and says how late the oldest task is. The
    # history is stood in: a gate's workspace is a few minutes old.
    past = {"added": [0, 0, 0, 0, 7, 3, 5, 0, 7, 4, 6, 5], "finished": [0, 0, 0, 0, 3, 4, 3, 0, 5, 6, 4, 2],
            "scope": [0, 0, 0, 0, 7, 10, 15, 15, 22, 26, 32, 37], "done": [0, 0, 0, 0, 3, 7, 10, 10, 15, 21, 25, 27]}
    new = {key: [0] * 11 + values[-1:] for key, values in past.items()}

    def history(weeks: dict):
        def answer(route) -> None:
            real = route.fetch()
            data = real.json()
            data["data"]["fields"]["reports"][0].update(weeks)
            route.fulfill(response=real, json=data)
        return answer

    def moved(now: int, before: int) -> str:
        if now == before:
            return "same as last week"
        return f"{'up' if now > before else 'down'} {abs(now - before)} on last week"

    def tile(name: str):
        return page.locator(f"main [data-figure='{name}']")

    def note(name: str):
        return tile(name).locator("[data-figure-note]")

    def value(name: str) -> int:
        return int(tile(name).locator("[data-figure-value]").inner_text())

    step("overview: each figure says how it moved on last week and draws its last eight weeks")
    first = (api(page, "ListProjects", {}) or [{}])[0]
    late = page.evaluate("() => { const d = new Date(Date.now() - 3 * 86400000);"
                         " return new Date(d.getTime() - d.getTimezoneOffset() * 60000).toISOString().slice(0, 10); }")
    api(page, "CreateTask", {"title": "Three days late", "project_id": first.get("__jid", ""), "due_date": late})
    page.route("**/TaskHistory", history(past))
    page.goto(f"{BASE}/overview")
    settle(page, "/overview", "Overview")
    expect(note("Added this week")).to_have_text("down 1 on last week")
    expect(tile("Added this week").get_by_role(
        "img", name="Added per week, last 8 weeks, oldest first: 7, 3, 5, 0, 7, 4, 6, 5", exact=True)).to_be_visible()
    expect(note("Done this week")).to_have_text(moved(value("Done this week"), 4))
    expect(note("Open")).to_have_text(moved(value("Open"), 7))
    for name in ("Done this week", "Open"):
        expect(tile(name).locator("svg[role=img]")).to_have_count(1)
    expect(tile("Overdue").locator("svg")).to_have_count(0)
    expect(note("Overdue")).to_have_text(re.compile(r"^oldest is \d+ days late$"))
    assert int(note("Overdue").inner_text().split()[2]) >= 3, note("Overdue").inner_text()
    # A direction is not good or bad here: its line reads in its note's grey.
    tints = tile("Done this week").evaluate(
        "cell => [cell.querySelector('[data-figure-note]'), cell.querySelector('svg')]"
        ".map(part => getComputedStyle(part).color)")
    assert len(set(tints)) == 1, f"the Done figure's note and line are tinted {tints}"

    # R17: the page opened on four tiles, with the finding in the second card;
    # Done per week drew eight weeks for one bar and ended 24 px above the card
    # beside it; the Projects card was two thirds empty; History read grey.
    step("overview: a sentence leads, the figures are cards, and one Throughput card ends with the worklist")
    close = page.get_by_role("button", name="Close the chat", exact=True)
    if close.is_visible():
        close.click()
    page.set_viewport_size({"width": 1440, "height": 900})
    late_n = value("Overdue")
    headline = page.locator("main [data-overview-headline]")
    expect(headline).to_have_text(re.compile(
        rf"^{late_n} tasks? (is|are) late(, | and ).*blocked.* on review\.$"))
    ink = page.evaluate("() => { const p = document.body.appendChild(document.createElement('span'));"
                        " p.style.color = 'var(--text-primary)'; const c = getComputedStyle(p).color; p.remove(); return c; }")
    red = tile("Overdue").locator("[data-figure-value]").evaluate("e => getComputedStyle(e).color")
    assert headline.locator("span span").first.evaluate("e => getComputedStyle(e).color") == red != ink, \
        "the sentence's late part is not the Overdue figure's red"
    cards = [tile(name).evaluate("e => { const r = e.getBoundingClientRect(), v = e.querySelector('[data-figure-value]')"
                                 ".getBoundingClientRect(), l = e.querySelector('dt').getBoundingClientRect();"
                                 " return {x: r.x, w: r.width, border: getComputedStyle(e).borderTopWidth,"
                                 " size: getComputedStyle(e.querySelector('[data-figure-value]')).fontSize,"
                                 " below: l.top >= v.bottom - 1}; }")
             for name in ("Done this week", "Added this week", "Open", "Overdue")]
    assert all(c["border"] != "0px" and c["size"] == "34px" and c["below"] for c in cards), \
        f"a figure is not a card of a 34 px value over its label: {cards}"
    assert all(b["x"] >= a["x"] + a["w"] + 7 for a, b in zip(cards, cards[1:])), f"the figures touch: {cards}"
    def card(name: str):
        return page.locator("main section").filter(has=page.get_by_role("heading", name=name, exact=True)).last
    needs, through = card("Needs someone now").bounding_box(), card("Throughput").bounding_box()
    assert abs(needs["y"] - through["y"]) < 1 and abs(needs["y"] + needs["height"] - through["y"] - through["height"]) < 1, \
        f"the worklist and Throughput do not end together: {needs} {through}"
    expect(card("Throughput").locator("[data-day]")).to_have_count(7)
    for gone in ("Done per week", "This week", "Updates this week"):
        expect(page.get_by_role("heading", name=gone, exact=True)).to_have_count(0)
    history_head = page.get_by_role("heading", name="History", exact=True)
    assert history_head.evaluate("e => getComputedStyle(e).color") == ink, "History's heading is not ink"
    spare = card("Projects").evaluate(
        "s => s.getBoundingClientRect().bottom - s.lastElementChild.lastElementChild.getBoundingClientRect().bottom")
    assert spare <= 18, f"the Projects card runs {spare} px past its rows"
    # R7: the stood-in history starts with four empty weeks, which are not drawn.
    expect(page.locator("main details table tbody tr")).to_have_count(8)
    page.set_viewport_size({"width": 1280, "height": 900})

    step("overview: a workspace in its first week says so once, in the subtitle, and draws no line")
    page.unroute("**/TaskHistory")
    page.route("**/TaskHistory", history(new))
    page.goto(f"{BASE}/overview")
    settle(page, "/overview", "Overview")
    expect(page.locator("main h1 + .meta")).to_have_text(re.compile(r"· first week, trends start next Monday$"))
    for name in ("Done this week", "Added this week", "Open"):
        expect(note(name)).to_have_text("")
    expect(page.locator("main").get_by_text("first week of history")).to_have_count(0)
    expect(page.locator("main [data-figure] svg")).to_have_count(0)
    expect(card("Burn-up")).to_contain_text("First week: 37 tasks so far, 27 of them done.")
    page.unroute("**/TaskHistory")






def load_failure_once(page) -> None:
    # The panel once blamed the connection for every failure. It names the
    # kind now: a server error, a reply the page cannot read (with another
    # page to go to), and offline, which reloads by itself on reconnect.
    step("overview: a failed load says which kind it was, and an offline one recovers by itself")
    snapshot = re.compile(r"/OverviewSnapshot$")
    alert = page.locator("main").get_by_role("alert")
    failed = json.dumps({"ok": False, "kind": "failed", "detail": "the endpoint failed"})
    garbled = json.dumps({"ok": True, "data": {"fields": {"reports": [{"counts": "no tally"}]}}})
    cases = (((500, failed), "Flowline could not answer just now.", 0),
             ((200, garbled), "This page hit a problem showing your data.", 1))

    def answer(status: int, body: str):
        return lambda route: route.fulfill(status=status, content_type="application/json", body=body)

    for (status, body), said, ways_out in cases:
        page.route(snapshot, answer(status, body))
        page.goto(f"{BASE}/overview")
        settle(page, "/overview", "Overview")
        expect(alert.get_by_text(said)).to_be_visible()
        expect(alert.get_by_role("link", name="Open the board", exact=True)).to_have_count(ways_out)
        expect(alert.get_by_role("button", name="Try again", exact=True)).to_be_visible()
        page.unroute(snapshot)
    # Both pages' code is in memory after these two clicks, so going offline
    # fails only the data.
    page.get_by_role("link", name=re.compile(r"^Agents")).filter(visible=True).first.click()
    expect(page.get_by_role("heading", name="Agents", exact=True).filter(visible=True).first).to_be_visible()
    page.context.set_offline(True)
    try:
        page.get_by_role("link", name="Overview", exact=True).click()
        expect(alert.get_by_text("You are offline.")).to_be_visible()
        expect(alert.get_by_role("button")).to_have_count(0)
    finally:
        page.context.set_offline(False)
    expect(alert).to_have_count(0)
    expect(page.get_by_role("group", name="Blocked", exact=True)).to_be_visible()


def phone_board_once(page, title: str) -> None:
    # A phone's first screen was a third chrome: a title bar, the project, the
    # tabs, the step line and the search row, with "Board" on it three times.
    # Two bars and a thin strip of steps stand there now, then the work.
    step("phone: the first task starts above y 160, and search waits behind an icon")
    page.set_viewport_size({"width": 390, "height": 844})
    page.evaluate("() => scrollTo({top: 0, behavior: 'instant'})")
    row = page.locator("[data-task-row]").filter(has_text=title).first
    expect(row).to_be_visible()
    page.wait_for_timeout(300)
    top = row.bounding_box()["y"]
    assert top < 160, f"on a 390 x 844 screen the first task starts at y {top}"
    expect(page.get_by_text("Board", exact=True).filter(visible=True)).to_have_count(1)
    expect(page.get_by_role("banner").get_by_role("heading", name="CI Project")).to_be_visible()
    search = page.locator("[data-board-search]").filter(visible=True)
    expect(search).to_have_count(0)
    page.get_by_role("button", name="Search and filters", exact=True).click()
    expect(search).to_have_count(1)
    search.fill("no such task")
    expect(page.locator("[data-task-row]")).to_have_count(0)
    toggle = page.get_by_role("button", name="Search and filters, 1 on", exact=True)
    toggle.click()
    expect(search).to_have_count(0)
    expect(toggle).to_have_attribute("aria-expanded", "false")
    toggle.click()
    search.fill("")
    page.get_by_role("button", name="Search and filters", exact=True).click()
    expect(row).to_be_visible()

    step("phone: New task is in the header")
    page.get_by_role("banner").get_by_role("button", name="New task", exact=True).click()
    dialog = page.locator("[data-new-task]")
    expect(dialog).to_be_visible()
    dialog.get_by_role("button", name="Cancel", exact=True).click()
    expect(dialog).to_be_hidden()

    # The strip names no step, so the header of the step in view sticks right
    # under it. A short window makes this board, one task long, scroll.
    step("phone: the step strip stays pinned over the step's header and opens every step as a menu")
    page.set_viewport_size({"width": 390, "height": 300})
    strip = page.locator("[data-step-strip]")
    expect(strip).to_have_accessible_name(f"Go to a step, now at {FIRST}")
    strip.click()
    items = page.get_by_role("menu").get_by_role("menuitem")
    expect(items).to_have_text([re.compile(f"^{name}") for name in FLOW])
    # The laid out height: the menu scales in, and a box read then is smaller.
    small = items.evaluate_all("els => els.map(el => el.offsetHeight).filter(h => h < 44)")
    assert small == [], f"steps in the menu are {small} px tall"
    items.filter(has_text="Done").click()
    expect(strip).to_have_accessible_name("Go to a step, now at Done")
    page.wait_for_function("() => scrollY > 60")
    page.wait_for_timeout(600)
    page.evaluate("() => scrollTo({top: 80, behavior: 'instant'})")
    page.wait_for_timeout(200)
    pinned = page.evaluate("""() => {
        const top = el => Math.round(el.getBoundingClientRect().top);
        const strip = document.querySelector('[data-step-strip]');
        const head = document.querySelector("[data-step][aria-label='Incoming']").firstElementChild;
        return {bar: Math.round(document.querySelector('header.sticky').getBoundingClientRect().bottom),
                strip: top(strip), under: Math.round(strip.getBoundingClientRect().bottom), head: top(head)};
    }""")
    assert pinned["strip"] == pinned["bar"] and pinned["head"] == pinned["under"], (
        f"scrolled, the phone's bars are {pinned}")
    page.set_viewport_size({"width": 1280, "height": 900})
    page.evaluate("() => scrollTo({top: 0, behavior: 'instant'})")
    expect(strip).to_be_hidden()


# One task in each shape that used to change a phone row's height: what the
# board is answered with while the row's shape is measured.
ROW_SHAPES = [
    {"title": "A title long enough that no phone holds it on one line, however small the type is set",
     "due_date": ""},
    {"category": "Payments and billing", "priority": "High", "due_date": "2020-01-06",
     "note_lead": "**2020-01-06:** Waiting on the vendor's key before this can be finished"},
    {"checklist_done": 0, "checklist_total": 12},
    {"ai_state": "coding", "category": "Checkout", "gh_issue_number": 128},
    {"status": "Blocked", "note_lead": "The design is not signed off", "checklist_done": 0, "checklist_total": 0},
    {"status": "In Progress", "pr_state": "merged", "pr_number": 44, "category": "Payments", "due_date": "2020-01-06"},
]

ROW_BOXES = """() => [...document.querySelectorAll('[data-task-row]')].map(row => {
    const box = el => el && el.checkVisibility() ? el.getBoundingClientRect() : null;
    const open = row.querySelector('[data-task-open]'), facts = row.querySelector('[data-row-facts]');
    const title = box(open), line = box(facts), edge = row.getBoundingClientRect().right;
    const slot = row.querySelector('[data-row-move-slot]');
    return {
        height: Math.round(row.getBoundingClientRect().height * 10) / 10,
        title_lines: Math.round(title.height / parseFloat(getComputedStyle(open).lineHeight)),
        facts: line ? facts.innerText.trim() : '',
        in_a_row: Boolean(line && title.right <= edge + .5 && line.right <= edge + .5
                          && line.top >= title.bottom - .5),
        arrow: Boolean(slot && slot.getBoundingClientRect().width > 2 && getComputedStyle(slot).opacity !== '0'),
    };
})"""


def phone_row_shape_once(page, title: str) -> None:
    # Issue #101: a phone's rows ran from 52 to 161 px, since a long title
    # wrapped and each fact a task held took a line of its own. A row is the
    # title over one line of facts, whatever it holds.
    step("phone: a row is 64 px and two lines whatever its task holds")
    task_id = page.locator("[data-task-row]").filter(has_text=title).first.get_attribute("data-task-row")

    def shaped(node) -> None:
        if isinstance(node, dict):
            for value in node.values():
                shaped(value)
        elif isinstance(node, list):
            mine = [row for row in node if isinstance(row, dict) and row.get("id") == task_id and "note_lead" in row]
            for row in mine:
                node.extend({**row, "id": f"shape-{n}", **shape} for n, shape in enumerate(ROW_SHAPES))
            for value in node if not mine else []:
                shaped(value)

    def in_shapes(route) -> None:
        answer = route.fetch()
        data = answer.json()
        shaped(data)
        route.fulfill(response=answer, json=data)

    page.route("**/BoardSnapshot", in_shapes)
    rows = page.locator("[data-task-row]")
    page.set_viewport_size({"width": 390, "height": 844})
    page.reload()
    expect(rows).to_have_count(len(ROW_SHAPES) + 1)
    for width in (390, 320, 820):
        page.set_viewport_size({"width": width, "height": 844})
        page.wait_for_timeout(300)
        boxes = page.evaluate(ROW_BOXES)
        heights = sorted({box["height"] for box in boxes})
        assert heights == [64], f"at {width} px the board's rows are {heights} px tall"
        assert all(box["title_lines"] == 1 and box["facts"] and box["in_a_row"] for box in boxes), (
            f"at {width} px a row is not a title over one line of facts: {boxes}")
        assert not any(box["arrow"] for box in boxes), f"at {width} px a row draws its arrow (R21 swipes): {boxes}"
        sideways = page.evaluate("() => document.documentElement.scrollWidth - innerWidth")
        assert sideways <= 0, f"at {width} px the board scrolls {sideways} px sideways"
    said = " | ".join(box["facts"] for box in boxes)
    for words in ("No date", "days late", "Payments and billing", "High", "#128", "The design is not signed off",
                  "Coding", "PR merged", "Mark done"):
        assert words in said, f"no row's line of facts says {words!r}: {said}"
    page.unroute("**/BoardSnapshot")
    page.set_viewport_size({"width": 1280, "height": 900})
    page.reload()
    expect(rows).to_have_count(1)


# Every control under a root whose hit area is less than 44 by 44 px, as a
# fingertip finds it: from its middle, outwards while the page still answers
# with it. A label answers for its control and a row for its title. Left out:
# links inside a sentence and the steps drawn on the flow line's canvas (its
# List view has the same steps). 43.5 is 44 less what stepping by half a px
# can lose.
SHORT_TARGETS = """rootSel => {
    const CONTROL = 'a[href], button, input:not([type=hidden]), select, textarea, summary, [role=menuitem], [role=menuitemradio], [role=menuitemcheckbox], [role=option]';
    const root = rootSel ? [...document.querySelectorAll(rootSel)].filter(e => e.checkVisibility()).pop() : document;
    const strip = document.querySelector('[data-step-strip]');
    const plain = document.head.appendChild(document.createElement('style'));
    plain.textContent = ':disabled, [data-disabled] { pointer-events: auto !important } [data-sonner-toaster] { display: none !important }';
    const owner = (x, y) => {
        const el = document.elementFromPoint(x, y);
        if (!el) return null;
        const control = el.closest(CONTROL), label = el.closest('label'), row = el.closest('[data-task-row]');
        if (control) return control;
        if (label && label.control) return label.control;
        if (row) return row.querySelector('[data-task-open]');
        const bar = strip && strip.getBoundingClientRect();
        return bar && bar.width && el.closest('main') && y >= bar.bottom && y < bar.top + 44 ? strip : null;
    };
    // Under 3 px, or inside a box clipped that small (a control kept for the
    // screen reader only, as a phone row's Move), nothing is drawn to press.
    const clipped = e => {
        for (let a = e; a && a !== document.body; a = a.parentElement) {
            if (a.getBoundingClientRect().width < 3 && (a === e || getComputedStyle(a).overflow !== 'visible')) return true;
        }
        return false;
    };
    const short = [];
    let seen = 0;
    const at = [scrollX, scrollY];
    for (const el of root.querySelectorAll(CONTROL)) {
        if (!el.checkVisibility() || el.closest('[aria-hidden=true], [inert], p, [data-prose], [data-canvas=flow]')) continue;
        if (clipped(el)) continue;
        el.scrollIntoView({block: 'center', inline: 'center', behavior: 'instant'});
        const b = el.getBoundingClientRect();
        const x = (Math.max(b.left, 0) + Math.min(b.right, innerWidth)) / 2;
        const y = (Math.max(b.top, 0) + Math.min(b.bottom, innerHeight)) / 2;
        const reach = (dx, dy) => { let n = 0; while (n < 200 && owner(x + dx * (n + .5), y + dy * (n + .5)) === el) n += .5; return n; };
        const size = owner(x, y) === el ? [reach(-1, 0) + reach(1, 0), reach(0, -1) + reach(0, 1)] : [0, 0];
        seen += 1;
        const name = (el.getAttribute('aria-label') || el.innerText || el.placeholder || el.name || el.tagName).trim().slice(0, 40);
        if (Math.min(...size) < 43.5) short.push(`${name} ${size.join(' x ')}`);
    }
    plain.remove();
    scrollTo({left: at[0], top: at[1], behavior: 'instant'});
    return {seen, short};
}"""


def touch_targets_once(page) -> None:
    # Issue #96: 26 of the 37 controls on a phone's board were under 44 px.
    # Below lg every control answers for 44, whatever it draws, so this walks
    # the pages and the surfaces that open over them.
    step("phone: every control answers for 44 by 44 px, on each page and in what opens over it")
    page.set_viewport_size({"width": 390, "height": 844})
    over = "[role=dialog]"
    menu = "[role=menu]"
    short: dict[str, list] = {}
    counts: dict[str, int] = {}

    def measure(where: str, root: str | None = None) -> None:
        if root:
            expect(page.locator(root).filter(visible=True).last).to_be_visible()
        page.wait_for_timeout(500)
        found = page.evaluate(SHORT_TARGETS, root)
        counts[where] = found["seen"]
        if found["short"]:
            short[where] = found["short"]

    def opened(path: str) -> None:
        page.goto(f"{BASE}{path}")
        expect(page.get_by_role("navigation", name="Pages", exact=True)).to_be_visible()
        expect(page.locator("main [aria-busy=true]")).to_have_count(0)
        if path in SHOWN:
            expect(page.locator(SHOWN[path]).first).to_be_visible()

    def press(name, root: str = "body") -> None:
        page.locator(root).filter(visible=True).last.get_by_role("button", name=name, exact=True).filter(visible=True).first.click()

    opened("/board")
    expect(page.locator("[data-task-row]").first).to_be_visible()
    measure("board")
    press("Search and filters")
    measure("board, search open")
    press("Filters")
    measure("filters", "[data-filter-panel]")
    press("Show tasks", "[data-filter-panel]")
    expect(page.locator("[data-filter-panel]")).to_have_count(0)
    press("Search and filters")
    page.locator("[data-step-strip]").click()
    measure("step menu", menu)
    page.keyboard.press("Escape")
    page.get_by_role("banner").get_by_role("button", name="New task", exact=True).click()
    measure("new task", over)
    press("Cancel", over)
    page.locator("[data-task-open]").first.click()
    measure("task sheet", over)
    press("Close", over)
    page.keyboard.press("?")
    measure("keyboard sheet", "[data-keyboard-sheet]")
    page.keyboard.press("Escape")
    press("Chat")
    measure("the chat", over)
    opened("/flowlines")
    measure("flow line")
    for path in ("/roadmap", "/overview", "/ai?tab=agents", "/ai?tab=activity", *SHOWN):
        opened(path)
        measure(path)
    page.get_by_role("navigation", name="Pages", exact=True).get_by_role("button", name="More", exact=True).click()
    measure("the Settings list", "[data-settings=window]")
    for key in SETTINGS_KEYS:
        settings_at(page, key)
        measure(f"Settings › {key}", "[data-settings=window]")
    settings_at(page, "projects")
    press("New project", "[data-settings=window]")
    measure("new project", "[role=dialog]:not([data-settings])")
    page.keyboard.press("Escape")
    page.keyboard.press("Escape")
    opened("/overview")
    page.get_by_role("banner").get_by_role("button", name=re.compile("^Workspace menu")).click()
    measure("the workspace menu", menu)
    page.keyboard.press("Escape")
    bot = builder_agent(page)
    opened("/ai")
    pane = skill_pane(page, bot)
    measure("a role's skill file")
    pane.get_by_role("button", name="More for this skill file", exact=True).click()
    measure("the skill file's menu", menu)
    page.keyboard.press("Escape")
    pane.get_by_role("button", name="Edit skill", exact=True).click()
    page.locator("#skill-text").fill("One line.")
    measure("a skill file being edited")
    pane.get_by_role("button", name="Discard", exact=True).click()
    empty = [where for where, n in counts.items() if n == 0]
    assert not empty, f"no control was found on {empty}"
    total = sum(len(names) for names in short.values())
    assert not short, f"{total} of {sum(counts.values())} controls answer for less than 44 px: {json.dumps(short)[:1500]}"

    # The strip draws 20 px, and the step's header has the 44 px under it. The
    # room no control holds there answers for the strip.
    step("phone: a press just under the step strip opens its menu, and a step's plus can be seen")
    opened("/board")
    expect(page.locator("[data-task-row]").first).to_be_visible()
    spot = page.evaluate("""() => {
        const bar = document.querySelector('[data-step-strip]').getBoundingClientRect(), y = bar.bottom + 12;
        for (let x = bar.left + 1; x < bar.right; x += 4) {
            if (!document.elementFromPoint(x, y).closest('a, button, input, label, [data-task-row]')) return [x, y];
        }
        return null;
    }""")
    assert spot, "no free room under the step strip"
    page.mouse.move(0, 0)
    plus = page.locator("[data-step] button[aria-label^='Add a task to']").first
    expect(plus).to_have_css("opacity", "1")
    page.mouse.click(*spot)
    expect(page.get_by_role("menu").get_by_role("menuitem").first).to_be_visible()
    page.keyboard.press("Escape")
    expect(page.get_by_role("menu")).to_have_count(0)
    page.set_viewport_size({"width": 1280, "height": 900})


def second_project_once(page) -> None:
    # Every step above runs on one project, and a list of one is never
    # compared. The default project's sort keys once gave nothing, so with a
    # second project a page opened before one was picked failed, and New task
    # opened nothing.
    step("projects: with a second one, a page opened before any is picked draws, on the first")
    made = api(page, "SaveProject", {"name": "Second project"})
    assert made and made.get("__jid"), f"the second project was not made: {made!r}"
    for path in ("/overview", "/roadmap"):
        page.evaluate("localStorage.removeItem('flowline_project')")
        page.goto(f"{BASE}{path}")
        settle(page, path, "Second project")
    expect(page.get_by_role("button", name="Project: CI Project. Change project", exact=True)).to_be_visible()

    step("projects: with a second one, the board's New task opens")
    page.goto(f"{BASE}/board")
    settle(page, "/board", "Second project")
    act(page, lambda: page.get_by_role("button", name="New task", exact=True).click())
    dialog = page.locator("[data-new-task]")
    expect(dialog).to_be_visible()
    dialog.get_by_role("button", name="Cancel", exact=True).click()
    expect(dialog).to_be_hidden()

    step("projects: on a phone the header's project is the picker, and the board follows it")
    page.set_viewport_size({"width": 390, "height": 844})
    bar = page.get_by_role("banner")
    bar.get_by_role("button", name="Project: CI Project. Change project", exact=True).click()
    page.get_by_role("menuitemradio", name="Second project", exact=True).click()
    expect(bar.get_by_role("button", name="Project: Second project. Change project", exact=True)).to_be_visible()
    expect(page.locator("[data-first-task]")).to_contain_text("No tasks in Second project yet")
    page.set_viewport_size({"width": 1280, "height": 900})

    # #15: a project's colour was its place in the list by name, so a new project
    # that sorts first took the first colour and moved every other one along.
    step("projects: a new project takes the next colour, and the others keep theirs")
    page.goto(f"{BASE}/board")
    settle(page, "/board", "Second project")
    before = project_tones(page)
    api(page, "SaveProject", {"name": "Alpha project"})
    page.goto(f"{BASE}/board")
    settle(page, "/board", "Second project")
    expect(page.locator("aside").get_by_text("Alpha project", exact=True)).to_be_visible()
    after = project_tones(page)
    kept = {name: after.get(name) for name in before}
    assert kept == before and after.get("Alpha project") not in before.values(), f"colours {before} became {after}"
    title = page.evaluate("""() => (document.querySelector('h1 [class*="bg-project-"]') || {}).className || ''""")
    assert after["Second project"] in title, f"the title's dot is {title!r}, the sidebar's {after['Second project']}"

    # #291 item 13: a run on a task from no issue clones the project's only
    # repository or its main one, so two with no main one are not ready.
    step("project: with two repositories and no main one, Ready for agents asks for a main one")
    alpha = next(p["__jid"] for p in api(page, "ListProjects", {}) if p["name"] == "Alpha project")
    pair = ("ci-org/alpha-one", "ci-org/alpha-two")
    for full in pair:
        api(page, "AddRepo", {"full_name": full, "project_id": alpha})
    tab = project_tab(page, alpha)
    group = tab.locator("[data-settings-group=repos]")
    clone = tab.locator("[data-ready-item=repo]")
    expect(clone).to_have_attribute("data-done", "false")
    expect(clone).to_contain_text("Make one of them main.")
    with page.expect_response("**/SetMainRepo"):
        group.get_by_role("button", name=f"Make main: {pair[1]}", exact=True).click()
    expect(clone).to_have_attribute("data-done", "true")
    expect(clone).to_contain_text("alpha-two")
    for full in pair:
        with page.expect_response("**/RemoveRepo"):
            group.get_by_role("button", name=f"Remove {full}", exact=True).click()
        expect(group.locator(f"[data-project-repo='{full}']")).to_have_count(0)
    second = next(p["__jid"] for p in api(page, "ListProjects", {}) if p["name"] == "Second project")
    page.evaluate("id => localStorage.setItem('flowline_project', id)", second)


def new_project_once(page) -> None:
    # #291 item 9: the sidebar's + opened Settings › Projects and its dialog over
    # it, the Overview's link went to Settings, and a saved project stayed there.
    # Every door now opens one dialog over the page, and Save opens the project.
    step("projects: the sidebar's + opens New project over the page it is on, and Save opens it on the board")
    page.goto(f"{BASE}/roadmap")
    settle(page, "/roadmap", "Second project")
    page.locator("aside").get_by_role("button", name="New project", exact=True).click()
    dialog = page.get_by_role("dialog", name="New project", exact=True)
    expect(dialog).to_be_visible()
    expect(page.locator("[data-settings=window]")).to_have_count(0)
    assert page.url.endswith("/roadmap"), f"New project moved the page to {page.url}"
    dialog.get_by_role("textbox").first.fill("Third project")
    dialog.get_by_role("button", name="Save", exact=True).click()
    page.wait_for_url("**/board")
    expect(dialog).to_have_count(0)
    expect(page.get_by_role("button", name="Project: Third project. Change project", exact=True)).to_be_visible()
    expect(page.locator("aside").get_by_text("Third project", exact=True)).to_be_visible()

    step("projects: ⌘K opens the same dialog over the page")
    page.keyboard.press("ControlOrMeta+k")
    box = page.get_by_label("Search pages, actions and tasks", exact=True)
    expect(box).to_be_focused()
    box.fill("new project")
    expect(page.get_by_role("option").filter(has_text="New project").first).to_have_attribute("aria-selected", "true")
    page.keyboard.press("Enter")
    expect(dialog).to_be_visible()
    on_top(page, "New project")
    page.keyboard.press("Escape")
    expect(dialog).to_have_count(0)
    assert page.url.endswith("/board"), f"⌘K's New project moved the page to {page.url}"


def activity_sidebar_once(page) -> None:
    # #291 item 3: Activity opened by its address read no workspace, so the
    # sidebar's Projects list stayed empty until another page filled it.
    step("ai: Activity opened by its address lists the sidebar's projects")
    page.goto(f"{BASE}/ai?tab=activity")
    expect(page.get_by_role("tab", name="Activity", exact=True)).to_have_attribute("aria-selected", "true")
    expect(page.locator("aside").get_by_text("Third project", exact=True)).to_be_visible()


def sign_out_once(page, email: str, password: str) -> None:
    # #291 items 1, 2 and 5: a person who signed out read that their session had
    # expired, a refused sign-in said the password was wrong, and ⌘K's Sign out
    # kept the workspace's name and the scoped project in the browser.
    step("signed out: Sign out says so, and a sign-in refused for too many tries says why")
    page.locator("aside[aria-label=Navigation]").get_by_role("button", name=re.compile("^Workspace menu")).click()
    page.get_by_role("menu").get_by_role("menuitem", name="Sign out", exact=True).click()
    page.wait_for_url("**/login")
    expect(page.locator("[data-auth-note=signed-out]")).to_have_text("You signed out. Sign in again whenever you are ready.")
    expect(page.locator("[data-auth-note=expired]")).to_have_count(0)
    # The account service says how long in Retry-After (737 s is 13 minutes, rounded up).
    page.route("**/__jac/auth/login", lambda route: route.fulfill(
        status=429, content_type="application/json", headers={"Retry-After": "737"},
        body=json.dumps({"ok": False, "kind": "rejected", "detail": "too many attempts: try again later"})))
    page.get_by_placeholder("you@company.com").fill(email)
    page.get_by_placeholder("••••••••••").fill(password)
    page.get_by_role("button", name="Sign in", exact=True).click()
    expect(page.get_by_text(
        "Too many sign-in attempts for this account. Try again in 13 minutes.", exact=True)).to_be_visible()
    expect(page.get_by_text("That email and password do not match.")).to_have_count(0)
    page.unroute("**/__jac/auth/login")

    step("signed out: ⌘K's Sign out forgets this workspace in the browser too")
    page.get_by_role("button", name="Sign in", exact=True).click()
    settle(page, "/board", "Third project")
    page.keyboard.press("ControlOrMeta+k")
    box = page.get_by_label("Search pages, actions and tasks", exact=True)
    expect(box).to_be_focused()
    box.fill("sign out")
    expect(page.get_by_role("option").filter(has_text="Sign out").first).to_have_attribute("aria-selected", "true")
    page.keyboard.press("Enter")
    page.wait_for_url("**/login")
    expect(page.locator("[data-auth-note=signed-out]")).to_be_visible()
    kept = page.evaluate("""() => ['flowline-org', 'flowline-account', 'flowline_project', 'flowline_session']
        .filter(k => localStorage.getItem(k) !== null)""")
    assert kept == [], f"⌘K's Sign out kept {kept} in this browser"


def project_tones(page) -> dict:
    """The sidebar's projects by name, each with its colour class."""
    return page.evaluate("""() => Object.fromEntries([...document.querySelectorAll('aside a, aside button')]
        .map(e => [e.innerText.split('\\n')[0].trim(), (e.querySelector('[class*="bg-project-"]') || {}).className || ''])
        .filter(([name, tone]) => tone).map(([name, tone]) => [name, tone.match(/bg-project-\\d/)[0]]))""")


def main() -> int:
    tag = uuid.uuid4().hex[:8]
    page_errors: list[str] = []
    console_errors: list[str] = []
    with sync_playwright() as pw:
        browser = getattr(pw, os.environ.get("FLOWLINE_GATE_BROWSER", "chromium")).launch()
        # The server counts registrations by client address; where it is run
        # with JAC_TRANSPORT_CLIENT_HEADER=x-gate-client each run is its own.
        context = browser.new_context(viewport={"width": 1280, "height": 900},
                                      extra_http_headers={"X-Gate-Client": f"browser-{tag}"})
        page = context.new_page()
        page.set_default_timeout(STEP_TIMEOUT_MS)
        page.on("pageerror", lambda err: page_errors.append(str(err)))
        page.on("console", lambda msg: console_errors.append(msg.text) if msg.type == "error" else None)
        try:
            run(page, tag)
        except Exception as exc:  # report the step, keep the screenshot
            page.screenshot(path="browser_gate_failure.png", full_page=True)
            print(f"FAIL {exc}")
            print(f"url at failure: {page.url}")
            for line in page_errors:
                print(f"page error: {line}")
            return 1
        finally:
            browser.close()
    for line in page_errors:
        print(f"page error: {line}")
    if page_errors:
        print("browser gate: FAIL (uncaught page errors)")
        return 1
    if console_errors:
        print(f"note: {len(console_errors)} console error line(s), first: {console_errors[0][:200]}")
    print("browser gate: PASS")
    return 0


if __name__ == "__main__":
    sys.exit(main())
