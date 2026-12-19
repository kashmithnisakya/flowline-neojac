#!/usr/bin/env python3
"""Playwright smoke against a running server: read the landing page's footer
as a visitor (links only, no stand-in text), sign up, finish the three-step
setup wizard on the Simple template, land on the board with the create dialog
open, create a task from the board's New task button and see its card survive
a reload, see the GitHub and AI columns stay away until each can fill
and the title column stop at its cap, see step headers carry no fill and an
empty step fold to one line that takes a dropped task (the drag is sent as
drag events, the one step that is not a real click or keystroke), see the
step line stay pinned while the board scrolls, mark the step in view and jump
to a step on a click, see a row keep its move arrow for hover and keyboard
focus, draw its checklist as a ring and nobody as a hollow avatar, see the
task sheet dock beside the
list with no column under it and cover the board behind a scrim in a
smaller window,
delete a second task only once its question is answered, see the
sidebar's open count follow a move to Done and back,
check the pages read the account once and mount after the board on
the cached workspace until a roster write drops it, turn on AI on its page,
give a role code review, create an agent and see its canvas draw, save and
read back,
check a proposal from Ask is drawn dashed on its step until it is applied
and a proposed move moves its task, make an MCP
access token on the Workspace page and see it answer until revoked, land
on GitHub's install redirect and check the page finishes it with exactly one
callback, save two filter sets on the board, rename one and read both back,
read the flow line's count of roles beside its key, be refused a role name
that exists in another case with the reason under the field, add a step and read it
last on the canvas, the board, the roadmap and the phone's list, read a
step's number off the task sheet as its place on the board, see the roadmap
open on the weeks that hold its work with people on its bars and today's line
behind them, change its size and fit it again from an empty window, open the
Overview with a task waiting on review and a blocked one, press its standup
button and see the wait count and Stop drop the answer that comes late,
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
    "AskOrPropose": "services.assistant.assistant",
    "BoardSnapshot": "services.board.board",
    "CompleteGithubInstall": "services.github.github",
    "CreateTask": "services.tasks.tasks",
    "DeleteStep": "services.flowlines.flowlines",
    "DeleteTask": "services.tasks.tasks",
    "DrainGithubEvents": "services.github.events",
    "GetFlowLine": "services.flowlines.flowlines",
    "GetTask": "services.tasks.tasks",
    "GetWorkspace": "services.workspace.workspace",
    "ListMembers": "services.roster.roster",
    "ListProjects": "services.projects.projects",
    "ListRoles": "services.roster.roster",
    "ListTasks": "services.tasks.tasks",
    "MoveStep": "services.flowlines.flowlines",
    "MoveTask": "services.tasks.tasks",
    "SaveAgent": "services.agents.crew",
    "SaveProject": "services.projects.projects",
    "SaveRole": "services.roster.roster",
    "SaveStep": "services.flowlines.flowlines",
    "SetChecklistItem": "services.tasks.tasks",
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


SETUP_ROOM = """() => {
    const box = e => { const b = e.getBoundingClientRect(); return {x: b.left, y: b.top, right: b.right, bottom: b.bottom, width: b.width}; };
    const go = [...document.querySelectorAll('main button')].filter(b => b.innerText.trim() === 'Continue')[0];
    return {field: box(document.getElementById('setup-org')), go: box(go), shown: box(document.querySelector('[data-setup-preview]')),
            sideways: document.documentElement.scrollWidth - innerWidth, height: innerHeight};
}"""


def setup_split_once(page) -> None:
    # Issue #83: setup was a 680 px form pinned to the top of a blank page.
    # The form is 400 px beside a picture of what the answers make, which
    # takes each name as it is typed and goes under the form below lg.
    step("setup wizard: the form sits beside a preview that takes the names typed")
    shown = page.locator("[data-setup-preview]")
    expect(shown, "setup draws no preview of what it makes").to_be_visible()
    expect(shown.locator("[data-preview=org]")).to_have_text("CI Org")
    expect(shown.locator("[data-preview=project]")).to_have_text("CI Project")
    expect(shown.locator("[data-preview=people]")).to_have_text("No people yet")
    expect(shown.locator("[data-preview=steps]")).to_have_count(0)
    room = page.evaluate(SETUP_ROOM)
    assert room["field"]["width"] <= 400, f"a setup field is {room['field']['width']:.0f} px wide"
    assert room["shown"]["x"] >= room["field"]["right"] and room["shown"]["bottom"] <= room["height"], (
        f"at 1280 px the preview is not beside the form and in view: {room}")

    step("setup wizard: on a phone the preview is under the form, with Continue above the fold")
    page.set_viewport_size({"width": 390, "height": 844})
    page.wait_for_timeout(300)
    room = page.evaluate(SETUP_ROOM)
    assert room["sideways"] <= 0 and room["go"]["bottom"] <= room["height"] and room["shown"]["y"] >= room["go"]["bottom"], (
        f"at 390 px the form, its button and the preview are {room}")
    short = page.evaluate(SHORT_TARGETS, None)
    assert short["seen"] >= 4 and not short["short"], f"setup's controls on a phone: {short}"
    page.set_viewport_size({"width": 1280, "height": 900})


def setup_people_once(page) -> None:
    step("setup wizard: the preview draws who was added, and nobody who was removed")
    faces = page.locator("[data-setup-preview] [data-preview=people]")
    expect(faces.locator("[role=img]")).to_have_attribute("aria-label", "Priya Ramanathan")
    expect(faces).to_contain_text("1 person")


def setup_steps_once(page) -> None:
    # The two templates differed by a count of dots (#83): each names its
    # steps now, and the preview lists the steps of the one chosen.
    step("setup wizard: each template names its steps, and the preview follows the choice")
    simple = ["To do", "Doing", "Review", "Done"]
    team = ["Incoming", "Ready", "Building", "Design", "In review", "Final check", "Done"]
    expect(page.locator("#tpl-simple [data-template-steps]"), "a template names no step").to_have_text(", ".join(simple))
    expect(page.locator("#tpl-jaseci [data-template-steps]")).to_have_text(", ".join(team))
    rows = page.locator("[data-setup-preview] [data-preview=steps] > *")
    expect(rows).to_have_text(simple)
    page.get_by_role("radio", name="Simple").press("ArrowDown")
    expect(page.get_by_role("radio", name="Software team")).to_have_attribute("aria-checked", "true")
    expect(rows).to_have_text(team)
    page.get_by_role("radio", name="Software team").press("ArrowUp")
    expect(rows).to_have_text(simple)
    expect(page.get_by_role("radio", name="Simple")).to_have_attribute("aria-checked", "true")


def run(page, tag: str) -> list[str]:
    email = f"ui-{tag}@flowline-ci.invalid"
    password = f"Pw-{tag}-Xy7!"
    title = f"UI task {tag}"

    landing_footer_once(page)
    landing_primary_once(page)
    landing_picture_once(page)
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

    step("setup wizard: workspace and first project, Enter submits")
    settle(page, "/setup", "Name your workspace")
    act(page, lambda: page.get_by_placeholder("Acme Robotics").fill("CI Org"))
    expect(page.get_by_text("Your name", exact=True)).to_have_count(0)
    page.get_by_placeholder("Website redesign").fill("CI Project")
    setup_split_once(page)
    page.get_by_placeholder("Website redesign").press("Enter")

    step("setup wizard: add a person by first and last name")
    expect(page.get_by_role("heading", name="Who works on CI Project?")).to_be_visible()
    page.get_by_placeholder("First name").fill("Priya")
    page.get_by_placeholder("Last name").fill("Raman")
    page.get_by_role("button", name="Add", exact=True).click()
    expect(page.get_by_text("Priya Raman", exact=True)).to_be_visible()

    step("setup wizard: remove a mistake, fix a name")
    page.get_by_placeholder("First name").fill("Oops")
    page.get_by_role("button", name="Add", exact=True).click()
    page.get_by_role("button", name="Remove Oops", exact=True).click()
    expect(page.get_by_role("button", name="Edit Oops", exact=True)).to_have_count(0)
    page.get_by_role("button", name="Edit Priya Raman", exact=True).click()
    expect(page.get_by_placeholder("Last name")).to_have_value("Raman")
    page.get_by_placeholder("Last name").fill("Ramanathan")
    page.get_by_role("button", name="Save", exact=True).click()
    expect(page.get_by_role("button", name="Edit Priya Ramanathan", exact=True)).to_be_visible()
    setup_people_once(page)
    page.get_by_role("button", name="Continue", exact=True).click()

    step("setup wizard: how work moves, Simple preselected")
    expect(page.get_by_role("heading", name="How does work move?")).to_be_visible()
    expect(page.get_by_role("radio", name="Simple")).to_have_attribute("aria-checked", "true")
    setup_steps_once(page)
    page.get_by_role("button", name="Open the board", exact=True).click()

    step("board: opens with the create dialog on the template's steps")
    settle(page, "/board", "Board")
    dialog = page.locator("[data-new-task]")
    expect(dialog).to_be_visible()
    dialog.get_by_role("button", name="Cancel", exact=True).click()
    expect(dialog).to_be_hidden()
    # A board with no task says so once, above its steps, and says where the
    # first one starts.
    expect(page.locator("[data-first-task]")).to_contain_text("The first one starts in To do.")
    columns = ["To do", "Doing", "Review", "Done"]
    for column in columns:
        expect(page.get_by_text(column, exact=True).filter(visible=True).first).to_be_visible()
    # Visible text alone could match a word elsewhere on the page, so the
    # flow line the wizard applied is checked exactly as well.
    steps = [[st["name"], st["kind"]] for st in api(page, "GetFlowLine", {"with_counts": False}) or []]
    expected = [[n, k] for n, k in zip(columns, ["start", "active", "handoff", "done"])]
    assert steps == expected, f"setup applied {steps}, expected {expected}"

    step("board: open via the project's tabs")
    page.get_by_role("link", name="Board", exact=True).click()
    settle(page, "/board", "Board")

    step("board: create a task")
    act(page, lambda: page.get_by_role("button", name="New task", exact=True).click())
    dialog = page.locator("[data-new-task]")
    expect(dialog).to_be_visible()
    title_input = dialog.locator("[data-task-title]")
    title_input.click()
    title_input.press_sequentially(title)
    expect(dialog.get_by_role("button", name="Create task", exact=True)).to_be_enabled()
    dialog.get_by_role("button", name="Create task", exact=True).click()
    expect(dialog).to_be_hidden()

    step("board: the task row renders and survives a reload")
    card = page.get_by_role("button", name=title, exact=True)
    expect(card).to_be_visible()
    page.reload()
    expect(page.get_by_role("button", name=title, exact=True)).to_be_visible()
    expect(page.locator("[data-first-task]")).to_have_count(0)

    # Nothing is connected and AI is off: neither column can fill, so neither
    # keeps its room, and the cells that stay sit under their heads.
    step("board: the GitHub and AI columns stay away while neither can fill")
    expect(page.locator("[data-board-heads]").get_by_text("Due", exact=True)).to_be_visible()
    shown = board_columns(page)
    assert shown == {"People": 0, "Due": 0}, f"the board's data columns are {shown}"

    # A wide row's spare room trails it, so People stays beside the title; in
    # a narrow board the title gives way before any other column does.
    step("board: the title column stops at its cap and the spare room trails the row")
    for width, capped in ((1280, True), (1920, True), (1100, False)):
        page.set_viewport_size({"width": width, "height": 900})
        page.wait_for_timeout(300)
        grid = row_tracks(page)
        wide, tail = grid["tracks"][1], grid["tracks"][-1]
        if capped:
            assert wide == grid["cap"] and tail > 40, f"at {width} px the row's tracks are {grid}"
        else:
            assert wide < grid["cap"] and tail == 40, f"at {width} px the row's tracks are {grid}"
        assert grid["people_after_title"] == grid["gap"], f"at {width} px People is not beside the title: {grid}"
    page.set_viewport_size({"width": 1280, "height": 900})

    # A header is the page's own colour over a hairline and sticks while its
    # rows scroll; a step with no task is one 30 px line, still a drop target.
    step("board: step headers carry no fill, and an empty step folds to a line that takes a drop")
    shape = step_shapes(page)
    head = shape["To do"]
    assert (head["fold"], head["filled"], head["hairline"], head["sticky"]) == ("false", False, True, True), (
        f"the To do header is {head}")
    for name in ("Doing", "Review", "Done"):
        assert (shape[name]["fold"], shape[name]["height"]) == ("true", 30), f"the empty step {name} is {shape[name]}"
    doing = page.locator("[data-step][aria-label='Doing']")
    expect(doing).to_contain_text("Doing is empty. Drop a task here, or press + to add one.")
    expect(doing.get_by_role("button", name="Add a task to Doing")).to_be_visible()
    drop_on(page, title, "Doing")
    expect(doing.get_by_role("button", name=title, exact=True)).to_be_visible()
    shape = step_shapes(page)
    assert (shape["To do"]["fold"], shape["Doing"]["fold"]) == ("true", "false"), f"after the drop the steps are {shape}"
    drop_on(page, title, "To do")
    expect(page.locator("[data-step][aria-label='To do']").get_by_role("button", name=title, exact=True)).to_be_visible()
    expect(doing).to_have_attribute("data-fold", "true")
    move_motion_once(page, title)

    # The step line stays on screen while the board scrolls, marks the step
    # in view and scrolls to a step on a click. A short window makes this
    # board, one task long, scroll. The drops above are still being answered:
    # each reply swaps its row in, so the counts are read once the last one
    # has said so. In this window "To do" lands on the page's last pixel, and
    # the page's end still marks the last step.
    step("board: the step line stays pinned, marks the step in view and jumps to a step on a click")
    expect(page.get_by_text("Moved to To do", exact=True).first).to_be_visible()
    page.set_viewport_size({"width": 1280, "height": 300})
    page.evaluate("() => scrollTo(0, 0)")
    marked = page.locator("[data-step-line] [aria-current=location]")
    expect(marked).to_contain_text("To do")
    line = step_line(page)
    assert line["loads"] == {"To do": 100, "Doing": 0, "Review": 0, "Done": 0}, f"the step line's loads are {line}"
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
    expect(marked).to_contain_text("To do")
    page.mouse.wheel(0, 2000)
    expect(marked).to_contain_text("Done")
    page.set_viewport_size({"width": 1280, "height": 900})

    # A row is quiet at rest: its move arrow waits for the pointer or for
    # keyboard focus and stays while its menu is open, its checklist is a ring
    # beside the count, and a task nobody holds shows a hollow avatar.
    step("board: a row's arrow waits for hover or focus, its checklist is a ring and nobody a hollow avatar")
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
    expect(row.locator("[data-nobody]").filter(visible=True)).to_have_attribute("aria-label", "Unassigned")
    expect(row.get_by_text("Nobody", exact=True)).to_have_count(0)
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
    page.get_by_role("menuitem").filter(has_text="Review").first.click()
    handoff = page.get_by_role("dialog", name="Review handoff")
    expect(handoff).to_be_visible()
    handoff.get_by_placeholder("https://github.com/...").fill(pr)
    handoff.get_by_role("button", name="Save", exact=True).click()
    expect(handoff).to_be_hidden()
    expect(dialog.get_by_label("Pull request link", exact=True)).to_have_value(pr)
    expect(dialog.get_by_role("button", name="Save", exact=True)).to_have_count(0)
    dialog.get_by_role("button", name="Move", exact=False).first.click()
    page.get_by_role("menuitem").filter(has_text="To do").first.click()
    expect(handoff).to_be_hidden()
    dialog.get_by_role("button", name="Close", exact=True).click()
    expect(dialog).to_be_hidden()

    step("board: a row move into a handoff step opens with the task's PR link")
    page.get_by_role("button", name=f"Move {title}", exact=True).click()
    page.get_by_role("menuitem").filter(has_text="Review").first.click()
    expect(handoff).to_be_visible()
    expect(handoff.get_by_placeholder("https://github.com/...")).to_have_value(pr)
    handoff.get_by_role("button", name="Skip", exact=True).click()
    expect(handoff).to_be_hidden()
    page.get_by_role("button", name=f"Move {title}", exact=True).click()
    page.get_by_role("menuitem").filter(has_text="To do").first.click()

    delete_task_once(page, tag, title)
    sidebar_count_once(page, title)
    keyboard_sheet_once(page, title)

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
    one_create_agent_once(page)
    ai_switch_once(page)
    ai_responsibility_once(page)
    ai_agent_dialog_once(page)
    ai_agent_coding_once(page)
    agent_menus_once(page)
    ai_agent_canvas_once(page)
    ask_proposal_once(page)
    mcp_token_once(page)
    dashed_edges_once(page)
    github_install_once(page)
    filter_sets_once(page)
    filter_panel_once(page)
    ai_run_once(page)
    ai_roles_table_once(page)
    flow_roles_once(page)
    flow_fit_once(page)
    role_names_once(page)
    new_step_once(page)
    step_number_once(page)
    roadmap_fit_once(page)
    roadmap_agenda_once(page)
    overview_worklist_once(page)
    overview_figures_once(page)
    ask_wait_once(page)
    no_speech_once(page)
    load_failure_once(page)
    touch_targets_once(page)
    second_project_once(page)
    return []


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
    expect(picture).to_have_attribute("aria-label", re.compile("a line of five steps"))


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
    # The toolbar once said "1 task" beside it, open and Done added up; it
    # says each apart now, so its open figure is the sidebar's.
    step("board: a move to Done drops the sidebar's open count at once, the toolbar agrees, and a move back restores both")
    count = page.locator("aside[aria-label=Navigation] button", has_text="CI Project").locator("[data-open-count]")
    shown = page.locator("[data-board-count]")
    expect(count).to_have_text("1 open")
    expect(shown).to_have_text("1 open, 0 done")
    page.get_by_role("button", name=title, exact=True).first.click()
    sheet = page.locator("[data-task-sheet]")
    expect(sheet.get_by_label("Title", exact=True)).to_have_value(title)
    sheet.get_by_role("button", name="Move", exact=False).first.click()
    page.get_by_role("menuitem").filter(has_text="Done").first.click()
    expect(count).to_have_text("0 open")
    expect(shown).to_have_text("0 open, 1 done")
    sheet.get_by_role("button", name="Move", exact=False).first.click()
    page.get_by_role("menuitem").filter(has_text="To do").first.click()
    expect(count).to_have_text("1 open")
    expect(shown).to_have_text("1 open, 0 done")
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
    # Issue #93: a filter was a menu trip a facet (six clicks for a person and a
    # priority), no value said how many tasks it had, Due was no facet and
    # "person:priya" typed into search matched nothing. One popover holds every
    # facet now, and a value's count is what picking it leaves on the board.
    step("board: the Filter popover lists every facet with counts, and a pick leaves that many")
    project_id = ((api(page, "ListProjects", {}) or [{}])[0]).get("__jid", "")
    priya = [m for m in api(page, "GetWorkspace", {})["members"] if m["name"].startswith("Priya")][0]
    late = time.strftime("%Y-%m-%d", time.localtime(time.time() - 3 * 86400))
    made = [api(page, "CreateTask", {"title": title, "project_id": project_id, "assignee_ids": [priya["id"]], **more})
            for title, more in (("Facet late and high", {"due_date": late, "priority": "High"}),
                                ("Facet undated", {}))]
    page.goto(f"{BASE}/board")
    settle(page, "/board", "Board")
    opener = page.get_by_role("button", name=re.compile(r"^Filter( \d+)?$")).filter(visible=True).first
    panel = page.locator("[data-filter-panel]")
    count = page.locator("[data-board-count]").filter(visible=True)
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
    for facet in ("People", "Priority", "Due", "Estimate"):
        expect(panel.get_by_role("listbox", name=facet, exact=True)).to_be_visible()
    expect(panel.get_by_role("listbox", name="Due", exact=True).get_by_role("option")).to_have_text(
        [re.compile("^Overdue"), re.compile("^This week"), re.compile("^No date")])
    options = panel.get_by_role("option")
    assert options.count() == panel.locator("[role=option] [data-facet-count]").count() >= 9, \
        f"{options.count()} values, {panel.locator('[role=option] [data-facet-count]').count()} of them counted"
    # Three clicks for a person and a priority: the popover stays open between picks.
    for facet, name in (("People", "Priya"), ("Priority", "High")):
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
    assert focused() == ["option", "People", "true"], f"the popover opened with the focus on {focused()}"
    page.keyboard.press("Space")
    expect(value("People", "Priya")).to_have_attribute("aria-selected", "false")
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
    for typed, shown, hidden in (("person:priya priority:high", "Facet late and high", "Facet undated"),
                                 ("due:none person:\"priya r\"", "Facet undated", "Facet late and high"),
                                 ("due:overdue facet", "Facet late and high", "Facet undated")):
        search.fill(typed)
        expect(row(shown)).to_be_visible()
        expect(row(hidden)).to_have_count(0)
    search.fill("person:")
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


def ai_switch_once(page) -> None:
    # The AI page's switch: off in a new workspace, beside what it sends (the
    # Runs tab, where the page's older content lives), and turning it on asks
    # first and survives a reload.
    # Issue #82: the switch was a 32 px toggle labelled "Off" in the page's top
    # corner. A state card leads the page now, on every tab, and while AI is off
    # with nothing run "What is sent" has the room the empty Activity had.
    step("ai: a state card leads the page: off, what that means, and the switch")
    page.goto(f"{BASE}/ai?tab=runs")
    card = page.locator("[data-ai-state]")
    expect(card).to_have_attribute("data-ai-state", "off")
    expect(card.get_by_role("heading", name="AI is off", exact=True)).to_be_visible()
    switch = card.get_by_role("switch", name="AI responsibilities")
    expect(switch).to_have_attribute("aria-checked", "false")
    said = page.evaluate("() => document.getElementById(document.querySelector('[data-ai-state] [role=switch]')"
                         ".getAttribute('aria-describedby')).innerText")
    assert "Ask is separate" in said, f"the switch is described by: {said!r}"
    tabs = page.get_by_role("tablist", name="AI", exact=True)
    assert card.bounding_box()["y"] + card.bounding_box()["height"] <= tabs.bounding_box()["y"], "the card is under the tabs"
    for tab in ("Agents", "Models and keys", "Runs and responsibilities"):
        page.get_by_role("tab", name=tab, exact=True).click()
        expect(card.get_by_role("heading", name="AI is off", exact=True)).to_be_visible()

    step("ai: the switch starts off beside what it sends, which has Activity's room")
    expect(page.get_by_text("The task's title and the first line of its notes.", exact=True)).to_be_visible()
    sent = page.get_by_role("region", name="What is sent", exact=True).bounding_box()
    runs = page.get_by_role("region", name="AI activity", exact=True).bounding_box()
    assert sent["width"] > runs["width"] and sent["x"] < runs["x"], f"what is sent {sent} against activity {runs}"
    expect(page.get_by_text("AI work belongs to a role.", exact=False)).to_be_visible()

    step("ai: turning it on asks first, and an answer of no keeps it off")
    switch.focus()
    page.keyboard.press("Space")
    dialog = page.locator("[role=dialog][data-state=open]")
    expect(dialog.get_by_text("Turn on AI responsibilities?", exact=True)).to_be_visible()
    dialog.get_by_role("button", name="Keep it off", exact=True).click()
    expect(dialog).to_be_hidden()
    expect(switch).to_have_attribute("aria-checked", "false")
    # The dialog is opened from state, so the switch takes focus back itself.
    expect(switch).to_be_focused()

    step("ai: turning it on is kept across a reload")
    at = switch.bounding_box()
    switch.click()
    dialog = page.locator("[role=dialog][data-state=open]")
    dialog.get_by_role("button", name="Turn on", exact=True).click()
    expect(page.get_by_text("AI responsibilities turned on", exact=True)).to_be_visible()
    expect(switch).to_have_attribute("aria-checked", "true")
    expect(card.get_by_role("heading", name="AI is on", exact=True)).to_be_visible()
    assert switch.bounding_box() == at, f"the switch moved as its words changed: {at} to {switch.bounding_box()}"
    page.reload()
    switch = page.get_by_role("switch", name="AI responsibilities")
    expect(switch).to_have_attribute("aria-checked", "true")
    expect(page.locator("[data-ai-state=on]").get_by_text(re.compile(r"^since "))).to_be_visible()
    # On, Activity is the page's main column again.
    expect(page.locator("[data-ai-layout=busy]")).to_be_visible()


def ai_agents_once(page) -> None:
    # The page opens on its Agents tab; Models and keys is a tab of its own.
    step("ai: the page opens on Agents, with a tab for Models and keys")
    page.goto(f"{BASE}/ai")
    expect(page.get_by_role("tab", name="Agents", exact=True)).to_have_attribute("aria-selected", "true")
    expect(page.get_by_text("No agents yet", exact=True)).to_be_visible()
    page.get_by_role("tab", name="Models and keys", exact=True).click()
    expect(page.get_by_text("Agents use your own provider account", exact=False)).to_be_visible()


def one_create_agent_once(page) -> None:
    # Issue #92: an empty list drew Create agent twice, in the toolbar and in the
    # empty state. The empty state owns it, and the toolbar's comes with an agent.
    step("ai: with no agent yet, Create agent is drawn once, in the empty state")
    page.goto(f"{BASE}/ai")
    expect(page.get_by_text("No agents yet", exact=True)).to_be_visible()
    expect(page.get_by_role("button", name="Create agent", exact=True)).to_have_count(1)
    assert page.evaluate(FILLED_IN_VIEW) == [{"name": "Create agent", "header": False}], "more than one filled button"


def ai_responsibility_once(page) -> None:
    # A role made in Workspace gets code review on the AI page, with its own
    # instructions and mode, and both read back after a reload.
    # Issue #82: a role has one switch for a responsibility, which switches. It
    # makes the responsibility with the safest setting, and the line under the
    # role's name opens the rest.
    step("ai: add a role, then give it AI code review")
    page.goto(f"{BASE}/workspace?tab=roles")
    page.get_by_role("button", name="Add role", exact=True).first.click()
    page.get_by_placeholder("Role name").fill("Reviewer")
    page.get_by_role("button", name="Add role", exact=True).last.click()
    expect(page.get_by_role("link", name="Add AI to Reviewer", exact=True)).to_be_visible()
    page.get_by_role("link", name="Add AI to Reviewer", exact=True).click()
    expect(page.get_by_role("heading", name="AI", exact=True)).to_be_visible()
    # Reviewer owns no step, so it sits behind the line: the link's address
    # names it, and the table opens with it shown.
    switch = page.get_by_role("switch", name="Code review for Reviewer", exact=True)
    expect(switch).to_have_attribute("aria-checked", "false")
    expect(switch).to_be_in_viewport()
    top = "el => Math.round(el.getBoundingClientRect().top + scrollY)"
    at = switch.evaluate(top)
    switch.click()
    expect(switch).to_have_attribute("aria-checked", "true")
    line = page.get_by_role("button", name=re.compile(r"^Comments only, on every step it owns: edit code review for Reviewer$"))
    expect(line).to_be_visible()
    expect(page.locator("[role=dialog][data-state=open]")).to_have_count(0)
    assert switch.evaluate(top) == at, "the switch moved when its line was drawn under the role's name"
    line.click()
    dialog = page.locator("[role=dialog][data-state=open]")
    expect(dialog.get_by_text("Code review for Reviewer", exact=True)).to_be_visible()
    dialog.get_by_role("button", name="Request changes", exact=True).click()
    dialog.get_by_label("Instructions").fill("Check error handling.")
    dialog.get_by_role("button", name="Save", exact=True).click()
    expect(dialog).to_be_hidden()

    step("ai: the responsibility reads back after a reload")
    page.reload()
    line = page.get_by_role("button", name=re.compile(r"^May request changes, on every step it owns: edit code review for Reviewer$"))
    expect(line).to_be_visible()
    line.focus()
    page.keyboard.press("Enter")
    dialog = page.locator("[role=dialog][data-state=open]")
    expect(dialog.get_by_label("Instructions")).to_have_value("Check error handling.")
    expect(dialog.get_by_role("button", name="Request changes", exact=True)).to_have_attribute("aria-pressed", "true")
    dialog.get_by_role("button", name="Cancel", exact=True).click()
    expect(dialog).to_be_hidden()
    expect(line).to_be_focused()


def ai_roles_table_once(page) -> None:
    # Issue #82: the page drew one block a role, each with the same add button,
    # 640 px for one action in a workspace of eight roles. Issue #98: so eight
    # buttons were all named "AI code review". One table now: a role, the steps
    # it owns and a switch named for the role, with the roles that own no step
    # behind a line.
    step("ai: one table of roles, each control named for its role, step-less roles behind a line")
    # The two roles flow_roles_once makes next, made here first: one owns the
    # first step, one owns nothing, and neither has AI of its own.
    for name in ("Gate owner", "Gate idler"):
        api(page, "SaveRole", {"name": name, "color": "sky"})
    first = api(page, "GetFlowLine", {"with_counts": False})[0]
    api(page, "SaveStep", {"step_id": first["id"], "owner": "Gate owner"})
    page.goto(f"{BASE}/ai?tab=runs")
    panel = page.get_by_role("region", name="Responsibilities", exact=True)
    expect(panel.get_by_role("table")).to_have_count(1)
    rows = panel.locator("[data-role]")
    expect(rows).to_have_count(2)
    expect(panel.locator("[data-role='Gate owner']")).to_contain_text(first["name"])
    expect(panel.locator("[data-role='Reviewer']")).to_contain_text("Review")
    expect(panel.get_by_role("switch", name="Code review for Reviewer", exact=True)).to_have_attribute("aria-checked", "true")
    expect(panel.get_by_role("switch", name="Code review for Gate owner", exact=True)).to_have_attribute("aria-checked", "false")
    names = panel.evaluate("""el => [...el.querySelectorAll('button, a[href], [role=switch]')].filter(e => e.checkVisibility())
        .map(e => (e.getAttribute('aria-label') || e.innerText).trim())""")
    twice = sorted({n for n in names if names.count(n) > 1})
    assert not twice, f"controls in the table that share a name: {twice}"

    more = panel.locator("[data-more-roles]")
    expect(more).to_contain_text("1 more role owns no step yet, so a responsibility would never run.")
    show = more.get_by_role("button", name="Show it: the role with no step", exact=True)
    expect(show).to_have_attribute("aria-expanded", "false")
    top = "el => Math.round(el.getBoundingClientRect().top + scrollY)"
    at = show.evaluate(top)
    show.click()
    idler = panel.locator("[data-role='Gate idler']")
    expect(idler).to_contain_text("No step yet")
    hide = more.get_by_role("button", name="Hide it: the role with no step", exact=True)
    expect(hide).to_have_attribute("aria-expanded", "true")
    assert hide.evaluate(top) == at, "the button moved when it showed the roles behind it"
    assert idler.evaluate(top) > at, "the roles with no step are drawn above the line they sit behind"
    hide.click()
    expect(idler).to_have_count(0)


def ai_agent_dialog_once(page) -> None:
    # The gated server has no sandbox host, so an agent that writes code cannot
    # run there and the dialog must not offer what one needs.
    step("ai: the create dialog offers no tool or duty that needs a sandbox")
    page.goto(f"{BASE}/ai")
    page.get_by_role("button", name="Create agent", exact=True).first.click()
    dialog = page.locator("[role=dialog][data-state=open]")
    dialog.get_by_role("button", name=re.compile("^Reviewer")).click()
    for _ in range(2):
        dialog.get_by_role("button", name="Next", exact=True).click()
    expect(dialog.get_by_role("button", name="comment_on_pr", exact=True)).to_be_visible()
    expect(dialog.get_by_role("button", name="Review pull requests", exact=True)).to_be_visible()
    for name in ("Implement the task", "read_repo", "edit_repo", "run_commands", "open_pr"):
        expect(dialog.get_by_role("button", name=name, exact=True)).to_have_count(0)
    page.keyboard.press("Escape")
    expect(dialog).to_be_hidden()


def ai_agent_coding_once(page) -> None:
    # The same dialog told there is a host, with keys for two providers. Only that
    # reply is stood in, so the save meets the server's own refusal.
    step("ai: told of a sandbox host, the dialog asks what a coding agent runs on")

    def with_host(route) -> None:
        real = route.fetch()
        answer = real.json()
        data = answer["data"]
        keys = (data["fields"].get("reports") or data["reports"])[0]
        keys["sandbox_ready"] = True
        keys["models"] = [["openai:gpt-4o", "OpenAI / gpt-4o"], ["anthropic:claude-opus-5-5", "Anthropic / opus"]]
        route.fulfill(response=real, json=answer)

    page.route("**/ListAiKeys", with_host)
    page.goto(f"{BASE}/ai")
    dialog = page.locator("[role=dialog][data-state=open]")
    opener = page.get_by_role("button", name="Create agent", exact=True).first
    ahead = dialog.get_by_role("button", name="Next", exact=True)
    opener.click()
    dialog.get_by_role("button", name=re.compile("^Reviewer")).click()
    ahead.click()
    ahead.click()
    expect(dialog.get_by_text("Step 3 of 5: Tools", exact=True)).to_be_visible()
    dialog.get_by_role("button", name="Implement the task", exact=True).click()
    expect(dialog.get_by_text("Step 3 of 6: Tools", exact=True)).to_be_visible()
    ahead.click()
    expect(dialog.get_by_text("Step 4 of 6: Runs on", exact=True)).to_be_visible()
    picked = dialog.get_by_role("button", name="Claude Agent SDK", exact=True)
    expect(picked).to_have_attribute("aria-pressed", "true")
    expect(dialog.get_by_text("For now a run only reads the repository", exact=False)).to_be_visible()
    expect(dialog.get_by_label("Repository", exact=True)).to_have_text("The task's or its project's own")
    dialog.get_by_label("Allowed commands", exact=True).fill("npm test\n\nnpm run lint")
    ahead.click()
    ahead.click()
    model = dialog.get_by_label("Model", exact=True)
    expect(model).to_have_text("Choose a model")
    model.click()
    expect(page.get_by_role("option")).to_have_text(["Anthropic / opus"])
    page.keyboard.press("Escape")
    expect(page.get_by_role("listbox")).to_have_count(0)

    step("ai: the server's refusal shows on the step it is about, until the draft changes")
    with page.expect_request("**/SaveAgent") as sent:
        dialog.get_by_role("button", name="Create agent", exact=True).click()
    fields = sent.value.post_data_json["fields"]
    assert fields["runner"] == "claude" and "npm test" in fields["commands"], f"the save left out its setup: {fields}"
    expect(dialog.get_by_text("Step 3 of 6: Tools", exact=True)).to_be_visible()
    expect(dialog.get_by_role("alert")).to_have_text("This server is not set up to run coding agents.")
    expect(dialog.get_by_role("alert")).to_be_in_viewport(ratio=1)
    dialog.get_by_role("button", name="Implement the task", exact=True).click()
    expect(dialog.get_by_role("alert")).to_be_empty()
    expect(dialog.get_by_text("Step 3 of 5: Tools", exact=True)).to_be_visible()
    page.keyboard.press("Escape")
    expect(dialog).to_be_hidden()
    expect(opener).to_be_focused()
    page.unroute("**/ListAiKeys")
    page.goto(f"{BASE}/ai")


def agent_menus_once(page) -> None:
    # Issue #91: seven dropdowns of the agent forms were the browser's own, drawn
    # unlike every other menu, and the two labels of Defaults and limits sat 6.5 px
    # apart. Each is the registry's menu now, so the keyboard is checked here.
    step("ai: Defaults and limits has its labels level, and its dropdown is the app's own menu")

    def with_models(route) -> None:
        real = route.fetch()
        answer = real.json()
        data = answer["data"]
        keys = (data["fields"].get("reports") or data["reports"])[0]
        keys["models"] = [["openai:gpt-4o", "OpenAI / gpt-4o"], ["anthropic:claude-opus-5-5", "Anthropic / opus"]]
        route.fulfill(response=real, json=answer)

    page.route("**/ListAiKeys", with_models)
    page.goto(f"{BASE}/ai?tab=models")
    card = page.get_by_role("region", name="Defaults and limits", exact=True)
    menu = card.get_by_label("Default model for new agents", exact=True)
    expect(menu).to_be_visible()
    tops = page.evaluate("""() => ['lim-model', 'lim-budget'].map((id) => {
        const text = document.createRange();
        text.selectNodeContents(document.querySelector(`label[for="${id}"]`));
        return [text.getBoundingClientRect().top, document.getElementById(id).getBoundingClientRect().top];
    })""")
    assert abs(tops[0][0] - tops[1][0]) < 1 and abs(tops[0][1] - tops[1][1]) < 1, \
        f"the two fields of Defaults and limits are not level (label, control): {tops}"
    assert card.locator("select").count() == 0, "the default model is the browser's own dropdown"
    expect(menu).to_have_text("None")
    menu.focus()
    page.keyboard.press("Enter")
    rows = page.get_by_role("option")
    expect(rows).to_have_text(["None", "OpenAI / gpt-4o", "Anthropic / opus"])
    expect(rows.first).to_be_focused()
    page.keyboard.press("ArrowDown")
    expect(rows.nth(1)).to_be_focused()
    page.keyboard.press("Enter")
    expect(menu).to_have_text("OpenAI / gpt-4o")
    expect(menu).to_be_focused()

    step("ai: the dialog's dropdown closes on Escape and leaves the dialog open")
    page.goto(f"{BASE}/ai")
    dialog = page.locator("[role=dialog][data-state=open]")
    page.get_by_role("button", name="Create agent", exact=True).first.click()
    dialog.get_by_role("button", name=re.compile("^Reviewer")).click()
    dialog.get_by_role("button", name="Next", exact=True).click()
    event = dialog.get_by_label("Or when", exact=True)
    assert dialog.locator("select").count() == 0, "the event is the browser's own dropdown"
    expect(event).to_have_text("Task lands on the steps picked")
    event.click()
    page.get_by_role("option", name="A pull request merges", exact=True).click()
    expect(event).to_have_text("A pull request merges")
    event.click()
    expect(page.get_by_role("listbox")).to_be_visible()
    page.keyboard.press("Escape")
    expect(page.get_by_role("listbox")).to_have_count(0)
    expect(dialog.get_by_text("Step 2 of 5", exact=False)).to_be_visible()

    step("phone: a dropdown's rows answer for 44 px and its list stays on the screen")
    page.set_viewport_size({"width": 390, "height": 844})
    event.click()
    rows = page.get_by_role("option")
    expect(rows).to_have_count(4)
    page.wait_for_timeout(300)
    box = page.get_by_role("listbox").bounding_box()
    assert box["x"] >= 0 and box["x"] + box["width"] <= 390 and box["y"] >= 0 and box["y"] + box["height"] <= 844, \
        f"the open list runs off a 390 px screen: {box}"
    found = page.evaluate(SHORT_TARGETS, "[role=listbox]")
    assert found["seen"] == 4 and not found["short"], f"a dropdown's rows answer for less than 44 px: {found}"
    rows.first.click()
    found = page.evaluate(SHORT_TARGETS, "[role=dialog]")
    assert found["seen"] and not found["short"], f"the dialog's controls answer for less than 44 px: {found}"
    expect(event).to_have_text("Task lands on the steps picked")
    page.set_viewport_size({"width": 1280, "height": 900})
    page.keyboard.press("Escape")
    expect(dialog).to_be_hidden()
    page.unroute("**/ListAiKeys")
    page.goto(f"{BASE}/ai")


def ai_agent_canvas_once(page) -> None:
    # A created agent opens on its canvas. Every kind of node is opened there,
    # since each reads settings the others do not have. The agent goes again at
    # the end, so the runs the later steps count are the role's own.
    step("ai: Create agent opens its canvas, drawn from its setup")
    dialog = page.locator("[role=dialog][data-state=open]")
    page.get_by_role("button", name="Create agent", exact=True).first.click()
    dialog.get_by_role("button", name=re.compile("^Reviewer")).click()
    for _ in range(2):
        dialog.get_by_role("button", name="Next", exact=True).click()
    dialog.get_by_role("button", name="Review pull requests", exact=True).click()
    for _ in range(2):
        dialog.get_by_role("button", name="Next", exact=True).click()
    dialog.get_by_role("button", name="Create agent", exact=True).click()
    page.wait_for_url("**/agent?id=*")
    expect(page.get_by_role("heading", name="Reviewer agent", exact=True)).to_be_visible()
    nodes = page.locator("[data-node]")
    panel = page.get_by_label("Selected node")
    expect(nodes).to_have_count(5)
    expect(panel.get_by_text("Select a node to edit it.", exact=False)).to_be_visible()

    def node(title: str):
        return nodes.filter(has=page.get_by_text(title, exact=True))

    def pick(title: str) -> None:
        node(title).first.locator("> div").last.click()
        expect(panel.get_by_role("heading", name=title, exact=True)).to_be_visible()

    step("ai: the canvas edits every kind of node, and a step is switched twice")
    pick("When")
    for pressed in ("true", "false"):
        panel.get_by_role("button", name="Doing", exact=True).click()
        expect(panel.get_by_role("button", name="Doing", exact=True)).to_have_attribute("aria-pressed", pressed)
    pick("Tool")
    pick("Approval")
    approver = panel.get_by_label("Who approves", exact=True)
    approver.click()
    page.get_by_role("option", name="Reviewer", exact=True).click()
    expect(approver).to_have_text("Reviewer")
    pick("Prompt")
    panel.get_by_label("Prompt").fill("Look for missing tests.")
    page.get_by_role("button", name=re.compile("^Condition")).click()
    panel.get_by_label("Expression").fill("findings.blocking > 2")
    expect(node("If").get_by_text("findings.blocking > 2", exact=True)).to_be_visible()

    step("ai: the canvas saves, says so and reads back after a reload")
    page.get_by_role("button", name="Save flow", exact=True).click()
    expect(page.get_by_text("Flow saved", exact=True)).to_be_visible()
    expect(page.get_by_text("Unsaved changes", exact=True)).to_have_count(0)
    page.reload()
    expect(nodes).to_have_count(6)
    expect(node("Prompt").get_by_text("Look for missing tests.", exact=True)).to_be_visible()
    pick("If")
    expect(panel.get_by_label("Expression")).to_have_value("findings.blocking > 2")
    pick("Approval")
    expect(panel.get_by_label("Who approves", exact=True)).to_have_text("Reviewer")

    step("ai: Edit on the agents list saves and says so, and Delete takes the agent away")
    page.get_by_role("link", name="Back to agents", exact=True).click()
    page.get_by_role("button", name="Edit", exact=True).click()
    dialog.get_by_label("Agent name").fill("Careful reviewer")
    for _ in range(4):
        dialog.get_by_role("button", name="Next", exact=True).click()
    dialog.get_by_role("button", name="Save agent", exact=True).click()
    expect(page.get_by_text("Saved Careful reviewer", exact=True)).to_be_visible()
    expect(dialog).to_be_hidden()
    expect(page.get_by_role("button", name="Create agent", exact=True)).to_have_count(1)
    page.get_by_role("button", name="Delete", exact=True).click()
    page.get_by_role("button", name="Delete agent", exact=True).click()
    expect(page.get_by_text("No agents yet", exact=True)).to_be_visible()


def ask_proposal_once(page) -> None:
    # Ask's one input, with the server's reply stood in (ask_gate.py drives
    # the server's side): what is under test is what the client does with a
    # proposal. It is drawn dashed on the step it names, nothing is saved, and
    # Apply creates or moves by the ids the proposal carries.
    title = "Proposed by the gate"
    steps = api(page, "GetFlowLine", {}) or []
    first = next(s for s in steps if s["kind"] == "start")
    active = next(s for s in steps if s["kind"] == "active")
    said = {"reply": {"kind": "change", "text": "", "proposal": {
        "kind": "create_task", "title": title, "project": "", "assignee": "", "status": "In Progress",
        "priority": "", "category": "", "due_date": "", "note": "", "confidence": "high",
        "step": active["name"], "step_id": active["id"], "task_id": ""}}}

    def move_to(step: dict, task_id: str) -> dict:
        return {"kind": "change", "text": "", "proposal": {
            "kind": "move_task", "title": title, "project": "", "assignee": "", "status": "Backlog",
            "priority": "", "category": "", "due_date": "", "note": "", "confidence": "high",
            "step": step["name"], "step_id": step["id"], "task_id": task_id}}

    def answer(route) -> None:
        route.fulfill(status=200, content_type="application/json",
                      body=json.dumps({"ok": True, "data": {"fields": {
                          "message": "", "from_date": "", "to_date": "", "project_id": "", "reports": [said["reply"]]}}}))

    def tell(text: str) -> None:
        composer = page.get_by_label("Ask, or describe a change", exact=True)
        composer.fill(text)
        composer.press("Enter")

    step("ask: one input, and a change comes back as a dashed row on the step it names")
    page.route("**/AskOrPropose", answer)
    page.goto(f"{BASE}/board")
    settle(page, "/board", "Board")
    page.get_by_role("button", name=re.compile(r"^Ask")).first.click()
    tell("Add a task for the gate")
    card = page.locator("[data-proposal-card=pending]")
    expect(card.get_by_text(title, exact=True)).to_be_visible()
    expect(card.get_by_text(active["name"], exact=True)).to_be_visible()
    row = page.locator("[data-proposal]")
    expect(row.get_by_text(title, exact=True)).to_be_visible()
    expect(page.locator(f"[data-step='{active['id']}'] [data-proposal]")).to_have_count(1)
    # The gate's window is 1280 wide, where docked Ask leaves the board the least
    # room: the columns give way so the title still reads in full.
    assert row.get_by_text(title, exact=True).evaluate("e => e.scrollWidth <= e.clientWidth"), "docked Ask squeezed the title"
    heads = page.locator("[data-board-heads]")
    expect(heads.get_by_text("Due", exact=True)).to_be_visible()
    expect(heads.get_by_text("GitHub", exact=True)).to_be_hidden()
    assert api(page, "ListTasks", {"scope": "all", "q": title}).get("total") == 0, "a proposal saved a task"

    step("ask: Apply makes it a real task on that step and the dashed row goes")
    card.get_by_role("button", name="Apply", exact=True).click()
    expect(page.locator("[data-proposal-card=applied]")).to_have_count(1)
    expect(row).to_have_count(0)
    expect(page.get_by_role("button", name=title, exact=True)).to_be_visible()
    made = (api(page, "ListTasks", {"scope": "all", "q": title}).get("rows") or [{}])[0]
    assert made.get("step_id") == active["id"], f"the task was made on {made.get('step_id')}, not the proposal's step"

    step("ask: a proposed move is drawn on the step it lands on and Apply moves that task")
    said["reply"] = move_to(first, made.get("id", ""))
    tell("Move it back to the start")
    expect(card.get_by_text("Proposed move", exact=True)).to_be_visible()
    expect(page.locator(f"[data-step='{first['id']}'] [data-proposal]")).to_have_count(1)
    assert api(page, "GetTask", {"task_id": made.get("id", "")}).get("step_id") == active["id"], "a proposal moved a task"
    card.get_by_role("button", name="Apply", exact=True).click()
    expect(page.locator("[data-proposal-card=applied]")).to_have_count(2)
    expect(row).to_have_count(0)
    assert api(page, "GetTask", {"task_id": made.get("id", "")}).get("step_id") == first["id"], "Apply did not move the task"

    step("ask: a move the server does not make is said so and stays unapplied")
    said["reply"] = move_to(active, "not-a-task")
    tell("Move it again")
    expect(card.get_by_text("Proposed move", exact=True)).to_be_visible()
    card.get_by_role("button", name="Apply", exact=True).click()
    expect(page.get_by_text(re.compile(r"^Could not ")).first).to_be_visible()
    expect(card).to_have_count(1)
    expect(page.locator("[data-proposal-card=applied]")).to_have_count(2)
    assert api(page, "GetTask", {"task_id": made.get("id", "")}).get("step_id") == first["id"], "a failed Apply moved the task"
    card.get_by_role("button", name="Dismiss", exact=True).click()
    expect(row).to_have_count(0)
    page.unroute("**/AskOrPropose")
    page.get_by_role("button", name="Close Ask", exact=True).click()


def mcp_ping(page, token: str) -> int:
    # One MCP call with the token the page showed, in the older protocol shape.
    answer = page.request.post(f"{BASE}/mcp", data=json.dumps({"jsonrpc": "2.0", "id": 1, "method": "ping"}),
                               headers={"Content-Type": "application/json", "Authorization": f"Bearer {token}"})
    return answer.status


def mcp_token_once(page) -> None:
    # The Workspace page's MCP section: a token is shown once, works as the
    # bearer token of /mcp, reads back as a row without its value, and stops
    # working the moment it is revoked.
    step("mcp: a new token is shown once and answers at /mcp")
    page.goto(f"{BASE}/workspace?tab=mcp")
    expect(page.get_by_text("No tokens yet.", exact=False)).to_be_visible()
    page.get_by_role("button", name="New token", exact=True).click()
    dialog = page.locator("[role=dialog][data-state=open]")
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
    row = page.get_by_role("list", name="Access tokens").get_by_role("listitem")
    expect(row).to_have_count(1)
    expect(row.get_by_text("CI client", exact=True)).to_be_visible()
    expect(row.get_by_text("Read and write", exact=True)).to_be_visible()
    expect(row.get_by_text(f"Ends in {token[-4:]}", exact=False)).to_be_visible()
    assert token not in page.content(), "the page still holds the token after a reload"
    row.get_by_role("button", name="Revoke", exact=True).click()
    dialog = page.locator("[role=alertdialog][data-state=open], [role=dialog][data-state=open]")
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
    page.goto(f"{BASE}/ai?tab=models")
    expect(page.get_by_text("This server cannot store keys yet", exact=False)).to_be_visible()
    expect(page.get_by_text("No key", exact=True).first).to_be_visible()
    found = page.evaluate(DASHED, "main")
    assert found == [], f"Models and keys draws a dashed edge on what is not AI's: {found}"
    page.unroute("**/ListAiKeys")

    step("board: a new task's fields are solid chips, and only Ask's is dashed")
    page.goto(f"{BASE}/board?new=1")
    dialog = page.locator("[role=dialog][data-state=open]")
    expect(dialog.get_by_role("button", name="More", exact=True)).to_be_visible()
    found = page.evaluate(DASHED, "[role=dialog][data-state=open]")
    assert found == ["Describe it to Ask"], f"the new task dialog's dashed edges are {found}"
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

    step("workspace: a role with no AI offers a plain Add AI")
    api(page, "SaveRole", {"name": "Dash probe"})
    page.goto(f"{BASE}/workspace?tab=roles")
    offer = page.get_by_role("link", name="Add AI to Dash probe", exact=True)
    expect(offer).to_be_visible()
    edge = offer.evaluate("e => getComputedStyle(e).borderTopStyle")
    # The probe goes again, so the later steps count the roles they make.
    page.evaluate(CALL, [spawn_url("SaveRole").rsplit("/", 1)[0] + "/DeleteRole", {"name": "Dash probe"}])
    assert "Dash probe" not in [r["name"] for r in api(page, "ListRoles", {})], "the probe role is still there"
    assert edge != "dashed", "Add AI on a role with no AI is drawn with AI's dashed edge"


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

    # The workspace page loads its lists once and the sections render from
    # props, so a jump between sections is a scroll, not a request (issue #228).
    step("cache: jumping between the workspace's sections makes no request")
    calls: list[str] = []
    page.on("request", lambda r: calls.append(r.url) if "/__jac/" in r.url else None)
    page.get_by_role("link", name="Workspace", exact=True).click()
    expect(page.get_by_role("heading", name="Organization", exact=True)).to_be_visible()
    page.wait_for_timeout(1000)
    del calls[:]
    for tab, marker in (("people", "Add person"), ("projects", "New project"), ("roles", "Add role"),
                        ("preferences", "Preferences"), ("organization", "Organization")):
        page.locator(f'a[href="/workspace?tab={tab}"]').first.click()
        expect(page.get_by_text(marker, exact=True).first).to_be_visible()
    page.wait_for_timeout(1000)
    assert not calls, f"tab switches made {len(calls)} requests: {calls}"

    # A roster write drops the cache: the page's own refetch is the one request,
    # and the overview then mounts on it.
    step("cache: a People save then the overview makes exactly one GetWorkspace")
    page.locator('a[href="/workspace?tab=people"]').first.click()
    expect(page.get_by_role("button", name="Add person", exact=True).first).to_be_visible()
    page.wait_for_timeout(1000)
    del hits[:]
    page.get_by_role("button", name="Add person", exact=True).first.click()
    dialog = page.locator("[role=dialog][data-state=open]")
    expect(dialog).to_be_visible()
    dialog.get_by_placeholder("First name").fill("Cache")
    dialog.get_by_placeholder("Last name").fill("Probe")
    dialog.get_by_role("button", name="Add person", exact=True).click()
    expect(dialog).to_be_hidden()
    expect(page.get_by_text("Cache Probe", exact=True).first).to_be_visible()
    page.get_by_role("link", name="Overview", exact=True).click()
    expect(page.get_by_role("heading", name="Overview", exact=True)).to_be_visible()
    page.wait_for_timeout(1500)
    workspace = [u for u in hits if called(u, "GetWorkspace")]
    assert len(workspace) == 1, f"GetWorkspace was requested {len(workspace)} times after the save, expected 1"
    assert not [u for u in hits if u.endswith("/__jac/auth/me")], "the account was read again after the first load"


CARDS = """() => {
    const probe = document.createElement('div'); document.body.append(probe);
    const read = v => { probe.style.backgroundColor = `var(${v})`; return getComputedStyle(probe).backgroundColor; };
    const card = read('--bg-elevated'), well = read('--bg-surface'); probe.remove();
    const drawn = [...document.querySelectorAll('.surface, [data-slot="card"], [data-slot="dialog-content"]')]
        .filter(e => e.getClientRects().length > 0);
    return {card, well, cards: drawn.length, fills: [...new Set(drawn.map(e => getComputedStyle(e).backgroundColor))]};
}"""


def card_surfaces_once(page) -> None:
    # #89: a card was the grey of a well on the Workspace, Overview and Setup
    # pages and white on the AI page. A card with no fill sits inside a card.
    step("surfaces: a card is the raised surface on the Workspace, Overview and AI pages, a dialog too, in both themes")

    def judge(where: str, own: bool) -> None:
        for theme in ("light", "dark"):
            page.emulate_media(color_scheme=theme)
            page.wait_for_timeout(250)
            got = page.evaluate(CARDS)
            assert got["card"] != got["well"], f"the card and the well are one colour: {got}"
            grey = [f for f in got["fills"] if f == got["well"]]
            assert not grey, f"{where}, {theme}: a card is the well's grey {got['well']}, not the card's {got['card']}: {got}"
            if own:
                odd = [f for f in got["fills"] if f not in (got["card"], "rgba(0, 0, 0, 0)")]
                assert got["cards"] > 0 and not odd, f"{where}, {theme}: a card is not the card surface {got['card']}: {got}"
        page.emulate_media(color_scheme="light")

    page.goto(f"{BASE}/workspace?tab=people")
    settle(page, "/workspace\\?tab=people", "People")
    expect(page.locator(".surface").first).to_be_visible()
    judge("the Workspace page", True)
    page.get_by_role("button", name="Add person").first.click()
    expect(page.locator('[data-slot="dialog-content"]')).to_be_visible()
    judge("the Add person dialog", True)
    page.keyboard.press("Escape")
    expect(page.locator('[data-slot="dialog-content"]')).to_have_count(0)
    page.goto(f"{BASE}/overview")
    settle(page, "/overview", "Overview")
    page.wait_for_timeout(800)
    judge("the Overview", False)
    page.goto(f"{BASE}/ai?tab=models")
    settle(page, "/ai\\?tab=models", "Models and keys")
    expect(page.get_by_text("Agents use your own provider account", exact=False)).to_be_visible()
    judge("the AI page's Models and keys", False)
    page.emulate_media(color_scheme="null")


def page_scroll_once(page) -> None:
    # A page change opens at the top rather than keeping the last page's scroll;
    # a link to a section on the new page opens that section, and only it.
    def scrolled_overview() -> None:
        page.goto(f"{BASE}/overview")
        settle(page, "/overview", "Overview")
        page.evaluate("window.scrollTo({top: 400, behavior: 'instant'})")
        page.wait_for_function("window.scrollY > 100")

    step("scroll: a new page opens at its top")
    scrolled_overview()
    page.get_by_role("link", name="Workspace", exact=True).filter(visible=True).first.click()
    expect(page.get_by_role("heading", name="Workspace", exact=True).filter(visible=True).first).to_be_visible()
    page.wait_for_timeout(400)
    assert page.evaluate("window.scrollY") == 0, "the new page kept the last page's scroll"

    step("workspace: a link to a section opens that section alone")
    scrolled_overview()
    page.get_by_role("button", name="New project", exact=True).filter(visible=True).first.click()
    page.wait_for_function(
        "window.location.search.includes('tab=projects')"
        " && document.getElementById('section-projects')"
        " && !document.getElementById('section-people')"
    )
    assert page.evaluate("window.scrollY") == 0, "a section opened scrolled down the page"

    step("workspace: the sidebar's plus opens the New project dialog, and again from the section")
    dialog = page.locator("[role=dialog][data-state=open]")
    expect(dialog.get_by_role("heading", name="New project", exact=True)).to_be_visible()
    assert "new=" not in page.evaluate("window.location.search"), "the ask stayed in the address"
    page.keyboard.press("Escape")
    expect(dialog).to_have_count(0)
    page.locator("button[aria-label='New project']").filter(visible=True).first.click()
    expect(dialog.get_by_role("heading", name="New project", exact=True)).to_be_visible()
    page.keyboard.press("Escape")
    expect(dialog).to_have_count(0)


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
    # side. Six sizes now, by role; 34 px and up is for the pages a visitor sees.
    step("type: every page draws its text at 12, 13, 15, 17 or 22 px, and a visitor's pages at 34 and up too")
    scale = {"12px", "13px", "15px", "17px", "22px"}
    off: dict[str, dict] = {}
    seen: set[str] = set()

    def measure(where: str, on, display: bool = False) -> None:
        on.wait_for_timeout(400)
        found = on.evaluate(TYPE_SIZES)
        assert found, f"no text was found on {where}"
        seen.update(found)
        wrong = {size: eg for size, eg in found.items()
                 if size not in scale and not (display and float(size[:-2]) >= 34)}
        if wrong:
            off[where] = wrong

    def opened(path: str) -> None:
        page.goto(f"{BASE}{path}")
        expect(page.get_by_role("navigation", name="Pages", exact=True).filter(visible=True).first).to_be_visible()
        expect(page.locator("main [aria-busy=true]")).to_have_count(0)

    for width in (1280, 390):
        page.set_viewport_size({"width": width, "height": 900})
        opened("/board")
        expect(page.locator("[data-task-row]").first).to_be_visible()
        measure(f"/board at {width}", page)
        page.locator("[data-task-open]").first.click()
        expect(page.locator("[role=dialog][data-state=open]").get_by_role("button", name="Close", exact=True)).to_be_visible()
        measure(f"the task sheet at {width}", page)
        for path in ("/flowlines", "/roadmap", "/overview", "/ai?tab=runs", "/ai?tab=agents", "/ai?tab=models",
                     "/workspace?tab=organization", "/workspace?tab=people", "/workspace?tab=projects",
                     "/workspace?tab=roles", "/workspace?tab=github", "/workspace?tab=mcp"):
            opened(path)
            measure(f"{path} at {width}", page)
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
        const group = el.matches('[aria-pressed]') ? el.closest('[role=group]') : null, box = group || el;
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
    # segmented control is its track, and a card of two lines is not one.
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
    page.get_by_role("button", name=re.compile(r"^Ask")).first.click()
    expect(page.get_by_label("Ask, or describe a change", exact=True)).to_be_visible()
    measure("Ask", page)
    page.get_by_role("button", name="Close Ask", exact=True).click()
    opened("/flowlines")
    measure("/flowlines", page)
    page.get_by_role("button", name="Edit", exact=True).click()
    expect(page.get_by_role("button", name="Add step", exact=True)).to_be_visible()
    measure("the flow line, editing", page)
    for path in ("/roadmap", "/overview", "/ai?tab=runs", "/ai?tab=agents", "/ai?tab=models",
                 "/workspace?tab=organization", "/workspace?tab=people", "/workspace?tab=projects",
                 "/workspace?tab=roles", "/workspace?tab=github", "/workspace?tab=mcp", "/workspace?tab=preferences"):
        opened(path)
        measure(path, page)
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
    # #81: the rail stuck 10 px lower than it sat, so beside a section taller
    # than the rail the page's title dropped from y 14 to y 24. A section's
    # header is above its group now, and its Add button is the group's last row.
    step("workspace: the title sits at one height in every section, and Add is a group's last row")
    page.goto(f"{BASE}/workspace")
    expect(page.get_by_role("heading", name="Organization", exact=True)).to_be_visible()
    seen = {}
    for tab in ("organization", "people", "projects", "roles", "github", "mcp", "preferences"):
        page.locator(f'a[href="/workspace?tab={tab}"]').first.click()
        page.wait_for_function("t => document.getElementById('section-' + t)", arg=tab)
        page.wait_for_timeout(300)
        seen[tab] = page.evaluate("""t => {
            const top = e => Math.round(e.getBoundingClientRect().top);
            const rail = document.querySelector('nav[aria-label="Workspace sections"]');
            const part = document.getElementById('section-' + t), group = part.lastElementChild;
            const add = group.lastElementChild && group.lastElementChild.querySelector(':scope > button');
            return {page: top(rail.querySelector('h1')), link: top(rail.querySelector('a')),
                    title: top(part.querySelector('h2')), group: top(group),
                    help: part.querySelectorAll(':scope > div:first-child p').length,
                    last: add ? add.textContent.trim() : ''};
        }""", tab)
    for what, said in (("page", "the Workspace title"), ("link", "the rail's first link"), ("group", "a section's group")):
        tops = {tab: at[what] for tab, at in seen.items()}
        assert len(set(tops.values())) == 1, f"{said} moves between sections: y {tops}"
    off = {tab: (at["title"], at["page"]) for tab, at in seen.items() if at["title"] != at["page"]}
    assert not off, f"a section's title is not on the rail title's line (title y, rail y): {off}"
    bare = [tab for tab, at in seen.items() if at["help"] != 1]
    assert not bare, f"no single line of help above the group in {bare}"
    adds = {tab: seen[tab]["last"] for tab in ("people", "projects", "roles", "mcp")}
    assert adds == {"people": "Add person", "projects": "New project", "roles": "Add role", "mcp": "New token"}, \
        f"the last row of a group is not its Add button: {adds}"


def github_install_once(page) -> None:
    # GitHub redirects back once, with a single-use code. The page mounts
    # twice on that load (see CLAUDE.md), and issue #187 was the second mount
    # firing the callback again: the two calls raced and left the connection
    # blank. So the assertion is the request count, not only the end state.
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
    # The install lands on /github, which renders the Workspace's GitHub
    # section and moves the address to /workspace?tab=github once it is done.
    settle(page, r"/(github|workspace\?tab=github)", "GitHub")
    try:
        expect(page.get_by_text("@stub-org", exact=True)).to_be_visible()
        expect(page.get_by_role("button", name="Disconnect", exact=True)).to_be_visible()
    except AssertionError as exc:
        # The server's answer says which check the callback tripped.
        raise AssertionError(f"install did not finish; callback answers: {answers}") from exc
    page.wait_for_timeout(1500)
    assert len(callbacks) == 1, f"CompleteGithubInstall was called {len(callbacks)} times, expected exactly 1"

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


def board_columns(page) -> dict:
    """The board's data columns on screen, by label: how far the first row's
    cell sits from its head (0 when they line up, None for a hidden cell)."""
    return page.evaluate("""() => {
        const row = document.querySelector('[data-task-row]');
        const cellOf = {1: 0, 2: 1, 3: 2, 4: 3};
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
    """Each step group on the board, by name: whether it is folded to a line,
    its height, and whether its first line (a header, or the fold) is filled,
    sits over a hairline and is sticky."""
    return page.evaluate("""() => {
        const canvas = getComputedStyle(document.body).backgroundColor;
        const out = {};
        for (const group of document.querySelectorAll('.board-rows [data-step]')) {
            const head = getComputedStyle(group.firstElementChild);
            out[group.getAttribute('aria-label')] = {
                fold: group.dataset.fold || null,
                height: Math.round(group.getBoundingClientRect().height),
                filled: ![canvas, 'rgba(0, 0, 0, 0)'].includes(head.backgroundColor),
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

    step("strips: on a phone the Workspace tabs fade where they are cut, and the open section's tab is whole")
    page.set_viewport_size({"width": 390, "height": 844})
    page.goto(f"{BASE}/workspace")
    expect(page.get_by_role("heading", name="Organization", exact=True)).to_be_visible()
    tabs = page.locator('nav[aria-label="Workspace sections"] a').first.locator("xpath=..")
    page.wait_for_timeout(400)
    cut = tabs.evaluate(STRIP)
    assert cut["hidden"] > 40 and cut["more"] == "end" and cut["fade"] != "none", \
        f"the Workspace tabs hide {cut['hidden']} px on their right and show no fade: {cut}"
    page.goto(f"{BASE}/workspace?tab=preferences")
    expect(page.get_by_role("heading", name="Preferences", exact=True)).to_be_visible()
    page.wait_for_timeout(400)
    last = tabs.evaluate(STRIP)
    assert last["more"] == "start" and last["marked"][0] >= 24 and last["marked"][1] >= 0, \
        f"the open section's tab is cut or under the fade (px from the left, from the right): {last}"
    tabs.locator("a").first.focus()
    page.wait_for_timeout(400)
    first = tabs.evaluate(STRIP)
    assert first["left"] == 0 and first["more"] == "end", f"the keyboard's focus on the first tab left it out of view: {first}"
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
    # starts and ends in To do, under a "Moved to To do" toast.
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
    drop_on(page, title, "Doing")
    expect(page.locator("[data-step][aria-label='Doing']").get_by_role("button", name=title, exact=True)).to_be_visible()
    page.wait_for_timeout(500)
    seen = page.evaluate(moves)
    assert len(seen["flown"]) == 1 and seen["flown"][0]["what"] == "row", f"a row dropped on Doing did not travel: {seen}"
    flight = seen["flown"][0]
    assert flight["ms"] == 260 and flight["easing"].startswith("cubic-bezier") and flight["to"] == "none", (
        f"the row's flight is {flight}")
    came = float(re.search(r",\s*(-?[\d.]+)px\)", flight["from"]).group(1))
    expect(flying).to_have_count(0)
    now = row.evaluate(top)
    assert abs(came - (was - now)) < 1.5, f"the row flew from {came} px away, and it was {was - now} px away: {flight}"

    page.emulate_media(reduced_motion="reduce")
    drop_on(page, title, "To do")
    expect(page.locator("[data-step][aria-label='To do']").get_by_role("button", name=title, exact=True)).to_be_visible()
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
    expect(page.locator("[data-step][aria-label='To do']").get_by_role("button", name=title, exact=True)).to_be_visible()
    expect(page.locator("[data-step][aria-label='Doing']")).to_have_attribute("data-fold", "true")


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
    stylesheet, the column gap, and how far People starts after the title."""
    return page.evaluate("""() => {
        const row = document.querySelector('[data-task-row]');
        const style = getComputedStyle(row);
        const base = getComputedStyle(document.documentElement);
        const title = row.children[0].getBoundingClientRect();
        const people = row.querySelector('[data-col="0"]').getBoundingClientRect();
        return {
            tracks: style.gridTemplateColumns.split(' ').map(parseFloat),
            cap: parseFloat(base.getPropertyValue('--row-title')) * parseFloat(base.fontSize),
            gap: parseFloat(style.columnGap),
            people_after_title: Math.round(people.left - title.right),
        };
    }""")


def api(page, name: str, body: dict):
    """A walker call as the signed-in browser makes it; the first report."""
    return page.evaluate(CALL, [spawn_url(name), body])


def ai_chip_catches_up(page, task_id: str) -> None:
    # A review can settle between the board's read and the sheet's first read,
    # and the board's poll shows it only up to 60 s later. This board answers
    # from before it settled, so only the sheet can correct the row.
    step("ai: a row still showing Queued catches up when its sheet finds the review done")

    def rewind(node) -> None:
        if isinstance(node, dict):
            if node.get("id") == task_id:
                node.update({"ai_state": "queued", "ai_outcome": ""})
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
    page.goto(f"{BASE}/board")
    settle(page, "/board", "Board")
    row = page.locator(f"[data-task-row='{task_id}']")
    chip = row.locator(".ai-chip").filter(visible=True)
    expect(chip).to_have_text("Queued")
    page.unroute("**/BoardSnapshot")
    row.get_by_text("Reviewed by AI", exact=True).click()
    runs = page.get_by_role("region", name="AI runs")
    expect(runs.get_by_text("Commented", exact=True)).to_be_visible()
    expect(chip).to_have_text("Reviewed", timeout=15_000)


def coding_run_once(page, task_id: str) -> None:
    # CI has no sandbox for a coding agent, so the review run above is answered
    # as a coding run, and its events are this step's. Everything else is real.
    step("ai: a coding run shows its plan, steps and messages as they arrive")
    run = {"kind": "implement", "key": "implement", "status": "running", "verdict": "", "comments": 0,
           "pr_number": 0, "pr_repo": "stub-org/ai-repo", "agent": "claude", "model": "anthropic:a-model",
           "review_url": "", "summary": "", "finished_at": "", "attempts": 1, "seq": 4}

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
        real = route.fetch()
        data = real.json()
        for row in data["data"]["fields"]["reports"][0]:
            row.update(run)
        route.fulfill(response=real, json=data)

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


def ai_run_once(page) -> None:
    # The task sheet's AI runs: Reviewer (given code review above) owns
    # Review, a task with a linked PR lands there, and the sheet follows the
    # run from the queue to the review on its own (the runner's fake model).
    step("ai: Review is the Reviewer's, and a task with a PR lands there")
    repo = "stub-org/ai-repo"
    body = json.dumps({"pulls": [{"repo": repo, "number": 5, "head_sha": "sha-5"}]}).encode()
    req = urllib.request.Request(f"{STUB}/_stub/pulls", data=body, method="POST",
                                 headers={"Content-Type": "application/json"})
    with urllib.request.urlopen(req, timeout=30) as resp:
        assert resp.status == 200, f"stub pulls {resp.status}"
    steps = {st["name"]: st for st in api(page, "GetFlowLine", {"with_counts": False})}
    api(page, "SaveStep", {"step_id": steps["Review"]["id"], "owner": "Reviewer"})
    first = (api(page, "ListProjects", {}) or [{}])[0]
    project_id = first.get("__jid", "")
    made = api(page, "CreateTask", {"title": "Reviewed by AI", "project_id": project_id,
                                    "step_id": steps["Doing"]["id"]})
    fields = {k: made.get(k, "") for k in ("title", "category", "priority", "status", "step_id", "due_date",
                                           "start_date", "notes", "issue_link", "reviewer_id", "review_due",
                                           "project_id")}
    fields.update({"task_id": made["id"], "tags": [], "estimate": 0.0, "assignee_ids": [],
                   "pr_link": f"https://github.com/{repo}/pull/5"})
    api(page, "UpdateTask", fields)
    landed = api(page, "MoveTask", {"task_id": made["id"], "step_id": steps["Review"]["id"]})
    assert landed.get("ai_state") == "queued", f"the move reported {landed.get('ai_state')!r}, expected 'queued'"

    step("ai: the flow line marks Review, the sheet shows the run reviewed")
    page.goto(f"{BASE}/flowlines")
    settle(page, "/flowlines", "Flow line")
    expect(page.locator(f"[data-step='{steps['Review']['id']}'] [data-step-ai]")).to_be_visible()
    # Wide enough that the list keeps its AI column beside the docked sheet.
    page.set_viewport_size({"width": 1600, "height": 900})
    page.goto(f"{BASE}/board?task={made['id']}")
    settle(page, "/board", "Board")
    runs = page.get_by_role("region", name="AI runs")
    expect(runs).to_be_visible()
    expect(runs.get_by_text("Commented", exact=True)).to_be_visible(timeout=90_000)
    expect(runs.get_by_role("link", name="View on GitHub")).to_be_visible()
    # The settled run refetches the task, so the row's chip settles with it.
    row = page.locator(f"[data-task-row='{made['id']}']")
    expect(row.locator(".ai-chip").filter(visible=True)).to_have_text("Reviewed", timeout=15_000)
    shown = board_columns(page)
    assert shown.get("AI") == 0, f"a row carries a review, the board's data columns are {shown}"
    ai_chip_catches_up(page, made["id"])
    coding_run_once(page, made["id"])
    page.set_viewport_size({"width": 1280, "height": 900})

    step("ai: the AI page lists the run with its task")
    page.goto(f"{BASE}/ai?tab=runs")
    expect(page.get_by_role("link", name="Reviewed by AI", exact=True)).to_be_visible()
    expect(page.get_by_text("Commented", exact=True)).to_be_visible()


def flow_roles_once(page) -> None:
    # The header once counted the roles that own a step and the key under the
    # diagram every role, both as a bare number of roles. The header says how
    # many of the workspace's roles own a step, so the two agree.
    step("flow line: the header says how many of the workspace's roles own a step")
    # Two roles with no AI of their own: one owns the first step, one nothing.
    for name in ("Gate owner", "Gate idler"):
        api(page, "SaveRole", {"name": name, "color": "sky"})
    first = api(page, "GetFlowLine", {"with_counts": False})[0]
    api(page, "SaveStep", {"step_id": first["id"], "owner": "Gate owner"})
    names = [r["name"] for r in api(page, "ListRoles", {})]
    owners = {st["owner"] for st in api(page, "GetFlowLine", {"with_counts": False})}
    owning = sum(1 for name in names if name in owners)
    assert 0 < owning < len(names), f"{owning} of {len(names)} roles own a step: the check needs both kinds"
    said = f"{owning} of {len(names)} roles {'owns' if owning == 1 else 'own'} a step"
    page.goto(f"{BASE}/flowlines")
    settle(page, "/flowlines", "Flow line")
    expect(page.get_by_text(said, exact=False).first).to_be_visible()
    expect(page.get_by_role("button", name=re.compile(r"^Roles"))).to_have_text(re.compile(rf"^Roles\s*{len(names)}$"))


FLOW_SHAPE = """() => {
  const view = document.querySelector('[data-canvas=flow]');
  const box = (el) => { const r = el.getBoundingClientRect(); return [r.left, r.top, r.right, r.bottom]; };
  const nodes = [...view.querySelectorAll('[data-step]')].map((el) => {
    const name = el.querySelector('.truncate');
    return { name: name.textContent, box: box(el), cut: name.scrollWidth > name.clientWidth + 0.5 };
  });
  const chips = [...view.querySelectorAll('[data-chip=label]')].map((el) => {
    const path = view.querySelector(`[data-wire="${el.dataset.for}"] path`);
    const m = path.getScreenCTM(), length = path.getTotalLength(), b = box(el);
    let on = false;
    for (let i = 0; i <= 80; i++) {
      const q = path.getPointAtLength(length * i / 80);
      const x = q.x * m.a + q.y * m.c + m.e, y = q.x * m.b + q.y * m.d + m.f;
      on = on || (x > b[0] && x < b[2] && y > b[1] && y < b[3]);
    }
    return { text: el.textContent, on, more: el.dataset.more === 'yes' };
  });
  const panel = document.querySelector('[data-panel=step-tasks]');
  return { frame: box(view), nodes, chips, panel: panel ? box(panel) : null };
}"""


def flow_fit_once(page) -> None:
    # The line once fitted 24 px from its frame and kept its zoom when the
    # frame changed, a label sat beside its arrow with three facts on it, and
    # an open step covered the steps under it (#80).
    step("flow line: fitted with room, each label on its arrow, a step opened beside the line, and Tidy")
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

    shape = page.evaluate(FLOW_SHAPE)
    assert shape["frame"][2] - shape["frame"][0] >= 1000, f"the canvas is {shape['frame']}: is Ask open?"
    assert not inside(shape, 44), f"{inside(shape, 44)} sit under 44 px from the frame"
    assert shape["chips"], "the line shows no label"
    for chip in shape["chips"]:
        assert chip["on"], f"the label {chip['text']!r} is off its own arrow"
        assert " · " not in chip["text"], f"the label {chip['text']!r} carries more than the arrow's name"

    # What the label used to carry is in its card, by mouse and by keyboard.
    chip = canvas.locator("[data-chip=label][data-more=yes]").first
    card = page.locator("[data-card=arrow]")
    chip.hover()
    expect(card).to_contain_text("moves when a review requests changes.")
    page.mouse.move(8, 8)
    expect(card).to_have_count(0)
    page.get_by_role("button", name="Fit", exact=True).focus()
    for _ in range(40):
        page.keyboard.press("Tab")
        if page.evaluate("() => document.activeElement.dataset.chip === 'label'"):
            break
    expect(card).to_contain_text("moves when a review requests changes.")
    page.keyboard.press("Escape")
    expect(card).to_have_count(0)

    # An open step takes its room beside the line, and the line fits again.
    canvas.locator("[data-step] button").first.click()
    expect(page.locator("[data-dock=step] [data-panel=step-tasks]")).to_be_visible()
    page.wait_for_timeout(600)
    shape = page.evaluate(FLOW_SHAPE)
    assert shape["panel"][0] >= shape["frame"][2] - 1, f"the step panel {shape['panel']} covers the canvas {shape['frame']}"
    assert not inside(shape, 12), f"{inside(shape, 12)} are out of the canvas beside the panel"
    canvas.locator("[data-step] button").first.click()
    expect(page.locator("[data-panel=step-tasks]")).to_have_count(0)

    # In Edit at a small zoom every name is whole (#21).
    page.set_viewport_size({"width": 1280, "height": 900})
    page.get_by_role("button", name="Edit", exact=True).click()
    expect(page.get_by_role("button", name="Add step", exact=True)).to_be_visible()
    page.wait_for_timeout(600)
    cut = [n["name"] for n in page.evaluate(FLOW_SHAPE)["nodes"] if n["cut"]]
    assert not cut, f"Edit cuts the names {cut}"

    # Tidy puts a step that was dragged off back in line, keeps the board's
    # order, and Undo gives the dragged place back.
    def places() -> list[dict]:
        steps = api(page, "GetFlowLine", {"with_counts": False})
        return sorted(sorted(steps, key=lambda s: s["sort_order"]), key=lambda s: s["x"])

    before = places()
    moved = before[1]
    api(page, "MoveStep", {"step_id": moved["id"], "x": moved["x"], "y": moved["y"] + 180.0})
    page.goto(f"{BASE}/flowlines")
    settle(page, "/flowlines", "Flow line")
    page.get_by_role("button", name="Edit", exact=True).click()
    page.get_by_role("button", name="Tidy", exact=True).click()
    toast = page.locator("[data-sonner-toast]").filter(has_text="Line tidied")
    expect(toast).to_be_visible()
    after = places()
    assert [s["name"] for s in after] == [s["name"] for s in before], "Tidy changed the board's order"
    assert [(s["x"], s["y"]) for s in after] == [(s["x"], s["y"]) for s in before], \
        f"Tidy left {[(s['name'], s['x'], s['y']) for s in after]}"
    toast.get_by_role("button", name="Undo", exact=True).click()
    for _ in range(40):
        if [s["y"] for s in places() if s["id"] == moved["id"]] == [moved["y"] + 180.0]:
            break
        page.wait_for_timeout(250)
    else:
        raise AssertionError("Undo did not put the step back where it was dragged")
    api(page, "MoveStep", {"step_id": moved["id"], "x": moved["x"], "y": moved["y"]})


def role_names_once(page) -> None:
    # #36: adding a role that exists closed the form and said nothing, and a
    # description typed with it replaced the one the role had. #18: another
    # case made a second role.
    step("roles: a name that exists, in any case, is refused under the field")
    api(page, "SaveRole", {"name": "Gate idler", "blurb": "Owns no step", "touch_blurb": True})
    before = [(r["name"], r["blurb"]) for r in api(page, "ListRoles", {})]
    page.goto(f"{BASE}/workspace?tab=roles")
    expect(page.get_by_text("Owns no step", exact=True).first).to_be_visible()
    page.get_by_role("button", name="Add role", exact=True).first.click()
    field = page.get_by_placeholder("Role name")
    taken = page.get_by_role("alert").filter(has_text="A role named Gate idler already exists")
    field.fill("gate IDLER")
    page.get_by_placeholder("What this role does (optional)").fill("Something else")
    field.press("Enter")
    expect(taken).to_be_visible()
    expect(field).to_have_value("gate IDLER")
    now = [(r["name"], r["blurb"]) for r in api(page, "ListRoles", {})]
    assert now == before, f"a refused name changed the roles from {before} to {now}"
    field.press("End")
    field.press_sequentially("s")
    expect(taken).to_have_count(0)
    page.get_by_role("button", name="Cancel", exact=True).click()
    expect(field).to_have_count(0)

    step("roles: a rename onto another role is refused the same way")
    row = page.get_by_role("listitem").filter(has=page.get_by_text("Gate owner", exact=True)).last
    row.get_by_role("button", name=re.compile("options|actions|more", re.I)).last.click()
    page.get_by_role("menuitem", name=re.compile("Rename|Edit")).click()
    expect(field).to_have_value("Gate owner")
    field.fill("gate idler")
    field.press("Enter")
    expect(taken).to_be_visible()
    page.get_by_role("button", name="Cancel", exact=True).click()
    expect(taken).to_have_count(0)


def step_groups(page, path: str, title: str) -> list[str]:
    """The step groups a page stacks, top to bottom, once the named task shows."""
    page.goto(f"{BASE}{path}")
    expect(page.get_by_text(title, exact=True).filter(visible=True).first).to_be_visible()
    return page.locator("main [data-step][aria-label]").evaluate_all(
        "els => els.map(e => e.getAttribute('aria-label'))")


def tasks_on(page, titles: dict) -> list[str]:
    """One dated task on each named step, so the roadmap draws its group; their ids."""
    steps = {st["name"]: st["id"] for st in api(page, "GetFlowLine", {"with_counts": False})}
    project = (api(page, "ListProjects", {}) or [{}])[0].get("__jid", "")
    today = page.evaluate("() => new Date().toLocaleDateString('en-CA')")
    return [api(page, "CreateTask", {"title": title, "project_id": project, "step_id": steps[name],
                                     "start_date": today, "due_date": today})["id"]
            for name, title in titles.items()]


def new_step_once(page) -> None:
    # The canvas once dropped a new card at its left edge, and the board and
    # the roadmap read the canvas left to right, so a new step came first.
    step("flow line: a step added by hand is the last one, on every page that lists steps")
    names = [st["name"] for st in api(page, "GetFlowLine", {"with_counts": False})] + ["Waiting"]
    page.goto(f"{BASE}/flowlines")
    settle(page, "/flowlines", "Flow line")
    page.get_by_role("button", name="Edit", exact=True).click()
    page.get_by_role("button", name="Add step", exact=True).click()
    page.get_by_label("Step name").fill("Waiting")
    page.get_by_role("button", name="Add to canvas", exact=True).click()
    place = page.get_by_text(re.compile(rf"^step \d+ of {len(names)}$"))
    expect(place).to_have_text(f"step {len(names)} of {len(names)}")
    titles = {names[0]: "Sits on the first step", "Waiting": "Sits on the new step"}
    made = tasks_on(page, titles)
    for path, listed in (("/board", names), ("/roadmap", [n for n in names if n in titles])):
        groups = step_groups(page, path, titles["Waiting"])
        groups = groups if path == "/board" else [g for g in groups if g in titles]
        assert groups == listed, f"{path} stacks {groups}, expected {listed}"
    page.set_viewport_size({"width": 390, "height": 844})
    page.goto(f"{BASE}/flowlines")
    rows = page.get_by_role("list", name="Steps in order").locator("> li")
    expect(rows).to_have_count(len(names))
    expect(rows.last).to_contain_text("Waiting")
    page.set_viewport_size({"width": 1280, "height": 900})
    clear_step(page, "Waiting", made)


def step_number_once(page) -> None:
    # The sheet once counted the steps in the order they were made. A step at
    # the canvas's left edge, where a drag can leave one, is the board's first
    # and the last made, so it tells the two orders apart.
    step("task sheet: a step's number is its place on the board")
    was_first = api(page, "GetFlowLine", {"with_counts": False})[0]["name"]
    api(page, "SaveStep", {"name": "Triage", "kind": "start", "x": 0.0, "y": 400.0})
    titles = {"Triage": "Sits on the moved step", was_first: "Sits on the next step"}
    made = tasks_on(page, titles)
    groups = step_groups(page, "/board", titles["Triage"])
    assert groups[:2] == list(titles), f"the board stacks {groups}, expected {list(titles)} first"
    for name, title in titles.items():
        page.locator("[data-task-open]").filter(has_text=title).click()
        sheet = page.locator("[role=dialog][data-state=open]")
        expect(sheet.get_by_text(re.compile(r"^step \d+ of \d+"))).to_have_text(
            re.compile(rf"^step {groups.index(name) + 1} of {len(groups)}\b"))
        page.keyboard.press("Escape")
        expect(sheet).to_be_hidden()
    clear_step(page, "Triage", made)


def clear_step(page, name: str, task_ids: list[str]) -> None:
    """Take a step and its tasks off again, so later steps read the line they expect."""
    for task_id in task_ids:
        api(page, "DeleteTask", {"task_id": task_id})
    steps = {st["name"]: st["id"] for st in api(page, "GetFlowLine", {"with_counts": False})}
    api(page, "DeleteStep", {"step_id": steps[name]})


# What the roadmap draws: its week labels, each bar with the weeks it lies in,
# its people and its words, and what is on top where today's line crosses it.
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
                solid: !/rgba\\(.*, 0?\\.?\\d+\\)$/.test(getComputedStyle(bar).backgroundColor)};
    });
    hit.remove();
    return {labels: weeks.map(e => e.innerText.trim()), bars};
}"""


def roadmap_fit_once(page) -> None:
    # Issue #79: the roadmap always drew twelve weeks, so three weeks of work
    # left nine columns blank and cut every name on a bar to a few letters.
    step("roadmap: opens on the weeks that hold its work, with at most a spare week at either end")
    project = (api(page, "ListProjects", {}) or [{}])[0].get("__jid", "")
    people = api(page, "ListMembers", {})
    today = date.fromisoformat(page.evaluate("() => new Date().toLocaleDateString('en-CA')"))
    work = {"Starts the roadmap": (-30, -24), "Crosses today": (-5, 5), "Ends the roadmap": (9, 16)}
    made = [api(page, "CreateTask", {"title": title, "project_id": project, "status": "In Progress",
                                     "assignee_ids": [people[0]["id"]] if title == "Crosses today" else [],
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

    step("roadmap: a bar shows faces and no name, its tooltip says who, and today is named once, behind the bars")
    held, nobody = bars["Crosses today"], bars["Ends the roadmap"]
    assert held["faces"] == [people[0]["name"]] and held["tip"].endswith(people[0]["name"]), f"{held}"
    assert nobody["faces"] == [] and nobody["tip"].endswith("nobody assigned"), f"{nobody}"
    assert bars["Starts the roadmap"]["tone"] == "late" and "overdue" in bars["Starts the roadmap"]["tip"], f"{bars}"
    assert drawn["labels"].count("Today") == 1, f"today is named {drawn['labels'].count('Today')} times"
    assert held["crossed"] and held["over"] and held["solid"], f"today's line shows through a bar: {held}"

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
    assert listed[now][0].startswith("This week") and listed[now][1]["days"] == 2, f"{listed[now]}"
    assert "to today" in listed[now][1]["facts"], f"the task that ends today says {listed[now][1]['facts']!r}"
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
    steps = {st["kind"]: st for st in api(page, "GetFlowLine", {"with_counts": False})}
    stuck = api(page, "SaveStep", {"name": "Blocked", "kind": "blocked", "color": "rose", "x": 500.0, "y": 260.0})
    first = (api(page, "ListProjects", {}) or [{}])[0]
    wanted = {"Waiting on review": ("Waits on a reviewer", steps["handoff"]["id"]),
              "Blocked": ("Stuck on a vendor", stuck["id"])}
    for title, step_id in wanted.values():
        made = api(page, "CreateTask", {"title": title, "project_id": first.get("__jid", "")})
        landed = api(page, "MoveTask", {"task_id": made["id"], "step_id": step_id})
        assert landed.get("step_id") == step_id, f"{title}: the move reported {landed.get('refused')!r}"
    page.goto(f"{BASE}/overview")
    settle(page, "/overview", "Overview")
    for label, (title, _) in wanted.items():
        group = page.get_by_role("group", name=label, exact=True)
        expect(group.get_by_text(title, exact=True)).to_be_visible()
    expect(page.get_by_text("Could not load the overview")).to_have_count(0)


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
        return int(tile(name).locator(".page-title").inner_text())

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
    # A direction is not good or bad here: its line reads in the label's grey.
    tints = tile("Done this week").evaluate(
        "cell => [cell.querySelector('dt'), cell.querySelector('[data-figure-note]'), cell.querySelector('svg')]"
        ".map(part => getComputedStyle(part).color)")
    assert len(set(tints)) == 1, f"the Done figure's label, note and line are tinted {tints}"

    step("overview: History's cards share a row height, and the update squares carry day initials")
    close = page.get_by_role("button", name="Close Ask", exact=True)
    if close.is_visible():
        close.click()
    page.set_viewport_size({"width": 1440, "height": 900})
    boxes = [page.locator("main section").filter(has=page.get_by_role("heading", name=name, exact=True))
             .last.bounding_box() for name in ("Burn-up", "Projects", "This week", "Updates this week")]
    for left, right in ((boxes[0], boxes[1]), (boxes[2], boxes[3])):
        assert left["y"] == right["y"], f"History's cards are not side by side: {boxes}"
        assert abs(left["height"] - right["height"]) < 1, f"History's cards differ in height: {boxes}"
    page.set_viewport_size({"width": 1280, "height": 900})
    off = page.evaluate("""() => {
        const letters = [...document.querySelectorAll('[data-day-initials] > *')];
        const squares = [...document.querySelector('[aria-label^="Updates by day"]').children];
        const mid = el => { const r = el.getBoundingClientRect(); return r.left + r.width / 2; };
        return {said: letters.map(el => el.innerText).join(''),
                off: Math.max(...letters.map((el, i) => Math.abs(mid(el) - mid(squares[i]))))};
    }""")
    assert off["said"] == "MTWTFSS" and off["off"] < 1, f"the day initials are {off}"

    step("overview: a workspace in its first week says so, and draws no line")
    page.unroute("**/TaskHistory")
    page.route("**/TaskHistory", history(new))
    page.goto(f"{BASE}/overview")
    settle(page, "/overview", "Overview")
    for name in ("Done this week", "Added this week", "Open"):
        expect(note(name)).to_have_text("first week of history")
    expect(page.locator("main [data-figure] svg")).to_have_count(0)
    page.unroute("**/TaskHistory")


def ask_wait_once(page) -> None:
    # The Overview's standup button, with the server's answer held back: CI has
    # no model, and what is under test is the wait. The line says what is being
    # done and counts, Stop gives the composer back, and the answer that comes
    # after Stop is dropped. The button once asked nothing at all.
    held: list = []
    headline = "Held back by the gate"

    def release() -> None:
        while not held:
            page.wait_for_timeout(100)
        held.pop().fulfill(status=200, content_type="application/json", body=json.dumps({"ok": True, "data": {"fields": {
            "period": "today", "from_date": "", "to_date": "", "reports": [{
                "headline": headline, "shipped": [], "in_flight": [], "blocked": [], "needs_attention": []}]}}}))

    step("ask: the Overview's standup button asks, and the wait says what it is doing and counts")
    page.route("**/WriteStandup", held.append)
    page.goto(f"{BASE}/overview")
    settle(page, "/overview", "Overview")
    page.get_by_role("button", name="Write today's standup").click()
    waiting = page.locator("[data-ask-waiting]")
    expect(waiting).to_contain_text("Writing the standup note")
    expect(waiting.locator("[data-ask-waited]")).to_have_text(re.compile(r"^\d+ s$"))

    step("ask: Stop gives the composer back, and the answer that comes late is dropped")
    waiting.get_by_role("button", name="Stop", exact=True).click()
    expect(page.locator("[data-ask-stopped]")).to_have_count(1)
    expect(waiting).to_have_count(0)
    composer = page.get_by_label("Ask, or describe a change", exact=True)
    expect(composer).to_be_editable()
    expect(composer).to_be_focused()
    release()
    page.wait_for_timeout(1500)
    expect(page.get_by_text(headline)).to_have_count(0)

    step("ask: an answer that is not stopped lands, and the wait line goes")
    page.get_by_role("button", name="Today's standup", exact=True).click()
    expect(waiting).to_be_visible()
    release()
    expect(page.get_by_text(headline)).to_be_visible()
    expect(waiting).to_have_count(0)
    expect(page.locator("[data-ask-stopped]")).to_have_count(1)
    page.unroute("**/WriteStandup")
    page.get_by_role("button", name="Close Ask", exact=True).click()


def no_speech_once(page) -> None:
    # Safari has speech recognition only as webkitSpeechRecognition, and some
    # browsers not at all. Ask reads the name on every page it is on, and
    # reading a missing one raised, so there the board drew nothing. Chromium has
    # both names: take one away, then both.
    for gone, offered in ((["SpeechRecognition"], 1), (["SpeechRecognition", "webkitSpeechRecognition"], 0)):
        step(f"ask: the board draws in a browser without {' or '.join(gone)}, "
             f"{'with' if offered else 'and without'} the Dictate button")
        other = page.context.new_page()
        other.set_default_timeout(STEP_TIMEOUT_MS)
        other.add_init_script(f"for (const name of {json.dumps(gone)}) delete window[name];")
        other.goto(f"{BASE}/board")
        left = other.evaluate("names => names.filter(name => name in window)", gone)
        assert left == [], f"the browser still has {left}: the check needs it gone"
        settle(other, "/board", "Board")
        composer = other.get_by_label("Ask, or describe a change", exact=True)
        if not composer.is_visible():
            other.locator("[data-ask-trigger]").filter(visible=True).first.click()
        expect(composer).to_be_visible()
        expect(other.get_by_role("button", name="Dictate", exact=True)).to_have_count(offered)
        other.close()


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
    page.get_by_role("link", name="Workspace", exact=True).filter(visible=True).first.click()
    expect(page.get_by_role("heading", name="Workspace", exact=True).filter(visible=True).first).to_be_visible()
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
    expect(strip).to_have_accessible_name("Go to a step, now at To do")
    strip.click()
    items = page.get_by_role("menu").get_by_role("menuitem")
    expect(items).to_have_text([re.compile(f"^{name}") for name in ("To do", "Doing", "Review", "Done")])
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
        const head = document.querySelector("[data-step][aria-label='To do']").firstElementChild;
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
     "due_date": "", "assignee_names": []},
    {"category": "Payments and billing", "priority": "High", "due_date": "2020-01-06",
     "note_lead": "**2020-01-06:** Waiting on the vendor's key before this can be finished"},
    {"assignee_names": ["Priya Ramanathan", "Ana Diaz", "Sam Okafor"], "checklist_done": 0, "checklist_total": 12},
    {"assignee_names": ["Priya Ramanathan", "Ana Diaz", "Sam Okafor", "Mei Chen"], "ai_state": "running",
     "category": "Checkout", "gh_issue_number": 128},
    {"status": "Blocked", "note_lead": "The design is not signed off", "checklist_done": 0, "checklist_total": 0},
    {"status": "In Progress", "pr_state": "merged", "pr_number": 44, "category": "Payments", "due_date": "2020-01-06"},
]

ROW_BOXES = """() => [...document.querySelectorAll('[data-task-row]')].map(row => {
    const box = el => el && el.checkVisibility() ? el.getBoundingClientRect() : null;
    const open = row.querySelector('[data-task-open]'), facts = row.querySelector('[data-row-facts]');
    const title = box(open), line = box(facts), who = box(row.querySelector('[data-row-who]'));
    const arrow = box(row.querySelector('.row-move'));
    return {
        height: Math.round(row.getBoundingClientRect().height * 10) / 10,
        title_lines: Math.round(title.height / parseFloat(getComputedStyle(open).lineHeight)),
        facts: line ? facts.innerText.trim() : '',
        in_a_row: Boolean(line && who && title.right <= who.left + .5 && line.right <= who.left + .5
                          && who.right <= arrow.left + .5 && line.top >= title.bottom - .5),
    };
})"""


def phone_row_shape_once(page, title: str) -> None:
    # Issue #101: a phone's rows ran from 52 to 161 px, since a long title
    # wrapped and each fact a task held took a line of its own. A row is the
    # title, one line of facts and the people beside both, whatever it holds.
    step("phone: a row is 64 px and two lines whatever its task holds")
    task_id = page.locator("[data-task-row]").filter(has_text=title).first.get_attribute("data-task-row")

    def shaped(node) -> None:
        if isinstance(node, dict):
            for value in node.values():
                shaped(value)
        elif isinstance(node, list):
            mine = [row for row in node if isinstance(row, dict) and row.get("id") == task_id and "assignee_names" in row]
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
            f"at {width} px a row is not a title over one line of facts with its people beside them: {boxes}")
        sideways = page.evaluate("() => document.documentElement.scrollWidth - innerWidth")
        assert sideways <= 0, f"at {width} px the board scrolls {sideways} px sideways"
    said = " | ".join(box["facts"] for box in boxes)
    for words in ("No date", "days late", "Payments and billing", "High", "#128", "The design is not signed off",
                  "Reviewing", "PR merged", "Mark done"):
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
    const short = [];
    let seen = 0;
    const at = [scrollX, scrollY];
    for (const el of root.querySelectorAll(CONTROL)) {
        if (!el.checkVisibility() || el.closest('[aria-hidden=true], [inert], p, [data-prose], [data-canvas=flow]')) continue;
        if (el.getBoundingClientRect().width < 3) continue;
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
    press("Ask")
    measure("Ask", over)
    opened("/flowlines")
    measure("flow line")
    press("Edit")
    measure("flow line, editing")
    for path in ("/roadmap", "/overview", "/ai?tab=agents", "/ai?tab=models", "/ai?tab=runs", "/workspace",
                 "/workspace?tab=projects", "/workspace?tab=roles", "/workspace?tab=github", "/workspace?tab=mcp",
                 "/workspace?tab=preferences", "/workspace?tab=people"):
        opened(path)
        measure(path)
    press("Add person")
    measure("add person", over)
    role = next(r for r in api(page, "ListRoles", {}) if r["name"] == "Reviewer")
    bot = api(page, "SaveAgent", {"name": "Thumb", "role_id": role["id"], "prompt": "Review.",
                                  "tools": ["read_pr", "comment_on_pr"], "access": {"suggest": True, "write": True}})
    assert bot and bot.get("agent"), f"the agent was not made: {bot!r}"
    opened(f"/agent?id={urllib.parse.quote(bot['agent']['id'])}")
    for title in ("When", "Prompt"):
        page.locator("[data-node]").filter(has=page.get_by_text(title, exact=True)).locator("> div").last.click()
        expect(page.get_by_label("Selected node").get_by_role("heading", name=title, exact=True)).to_be_visible()
        measure(f"agent canvas, {title}")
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
