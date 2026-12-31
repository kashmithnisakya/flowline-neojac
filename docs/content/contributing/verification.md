# Verification and CI

Changes are verified by the compiler's check and by smoke gates that drive the
built program over HTTP and in a real browser, on Postgres. Only `bridge`, the
small program for inside a sandbox, has unit tests.
{ .fl-lede }

## Before you push

```bash
exojac fmt --fix .                                    # format and apply the fixes
exojac check flowline                                 # the server space and the site
exojac check bridge && exojac test bridge             # only after touching bridge/
python3 tests/smoke/scale_check.py                    # type sizes on the scale, and the spacing ratchet
exojac build flowline                                 # the program and the pages
JAC_FLOWLINE_DATA=$PWD/.gate-data dist/flowline-*/flowline &
python3 tests/smoke/api_gate.py http://127.0.0.1:8000
```

- `exojac check flowline` checks the whole app at once: both spaces, every
  module and every wire in `archwire.jac`.
- Format with the release CI installs (`EXOJAC_VERSION` in
  `.github/workflows/ci.yml`). The formatter's output is the release's, so
  another release's formatting fails `exojac fmt --check .`.
- A build does not restart a running program, and a program left running
  keeps its port. Stop the old process before you start the new one.
- `JAC_FLOWLINE_DATA` gives the gates a data directory of their own, so they
  do not write into `.jac/data/flowline`.
- The program needs `DATABASE_URL` in its environment
  ([The database](../get-started/run-locally.md#the-database)). Give the
  gates a database of their own too: they sign up accounts and fill it.
- After touching walkers or `owned()`, run a two-account isolation gate (see
  [Tenancy and security](../concepts/security.md#verifying-isolation)).

## What CI runs

`.github/workflows/ci.yml` runs on every pull request and on pushes to `main`
and `dev`. It installs the exojac release `EXOJAC_VERSION` names.

=== "check: exojac check / fmt"

    1. Installs the pinned exojac and runs `exojac install`, since the check
       resolves imports in the PyPI packages `jac.toml` lists.
    2. `exojac check flowline` and `exojac check bridge`.
    3. `exojac fmt --check .`, which still runs when a check fails, so one
       run reports both.
    4. `tests/smoke/scale_check.py`, plain Python: it refuses a type size
       that is not one of the six roles in the pages' and components' own
       sources, and counts the gap and padding classes off the spacing
       scale against a baseline that may only go down.
    5. `exojac build bridge`, which has to give one file.
    6. `exojac test bridge`, which plays whole runs against
       `tests/smoke/fake_agent.py`.

=== "serve: app builds / API gates / browser"

    The job runs once, beside a `postgres:17` service container: `jac.toml`
    names the Postgres store plugin, so every build keeps its graph there.

    1. Installs the pinned exojac and runs `exojac install`, which also
       fetches the store plugin into `eco/jac`.
    2. **Build.** `exojac build flowline`, then `DATABASE_URL` and
       `JAC_STORE_TLS=off` in the job's environment
       ([The database](../get-started/run-locally.md#the-database)), and
       `exojac build bridge` for the coding run gate.
    3. Starts `tests/smoke/github_stub.py`, a local stand-in for the GitHub
       endpoints the app calls and for a repository to clone, and exports App
       variables pointing at it (`GITHUB_API_BASE`, `GITHUB_WEB_BASE`, a
       generated private key), with
       the [knobs the gates use](../get-started/configuration.md#knobs-the-gates-use).
    4. Starts the built program with `tests/smoke/serve.sh`, on
       `127.0.0.1:8000`, with its data in `.gate-data` and
       `JAC_TRANSPORT_CLIENT_HEADER=x-gate-client`, so each gate account
       counts as a client of its own against the registration limit.
    5. **API gate** (`tests/smoke/api_gate.py`): anonymous calls are `401`,
       register and sign-in work, the core walkers answer, paging and the
       tallies agree with the rows, a second account reaches none of the
       first's saved filter sets, a chat is refused on a server with no
       sandbox host and an id that is not the caller's chat is unknown, and a
       burst of concurrent reads succeeds.
    6. **Webhook gate** (`tests/smoke/webhook_gate.py`): the connect round
       trip binds the installation, the poll back-fills, signed deliveries are
       queued by the receiver and applied by the drain, workspaces stay
       isolated, and a scheduled pass runs.
    7. **Automation gate** (`tests/smoke/automation_gate.py`): the Software
       team template's steps, entry rules and triggers, a step's rule turning
       a manual move away, and GitHub labels, a linked PR, a review and a
       merge moving one issue down the line.
    8. **Agents gate** (`tests/smoke/agents_gate.py`): nothing starts the
       agents but a key and a person (no switch is served, and Start agents
       refuses with nothing kept while there is no key or no sandbox host), the
       workspace's own keys (sealed, never reported, an OpenAI one from before
       #195 asked for again), Claude or Codex for every role or for one, the agent the seed makes for each role that owns a step
       (its role, steps and duty fixed, its skill file Flowline's own for the
       role until it is edited), a project's main repository, two workspaces
       kept apart, and the run API refusing every caller without a run
       token.
    9. **MCP gate** (`tests/smoke/mcp_gate.py`): a workspace makes, lists and
       revokes access tokens, `/mcp` answers both protocol shapes and refuses
       what it should, every tool does what its walker does, a read-only
       token writes nothing, a token's calls are limited, and two
       workspaces' tokens reach nothing of each other.
    10. **Coding run gate** (`tests/smoke/acp_gate.py`): starts the server
       again with a stand-in sandbox, then plays whole coding runs through
       the built bridge with a scripted agent (`tests/smoke/fake_agent.py`),
       so no model and no container is needed. Nothing runs until Start agents,
       a saved key alone included, and what landed before gets no run. A move
       queues a run, its plan
       and steps come back, and it ends done with its sandbox gone; what
       stops a run from being queued is in the log; each of a run's two
       tokens opens only its own side, and the agent writes only the run's
       own task; two run at once and the rest wait; a cancel, a deleted
       task, a killed sandbox, the time limit and a restart of the server
       end as they should; a second workspace sees none of it; a run that
       waits while the day's tokens run out is skipped; removing the key
       cancels what runs; and a key the agent cannot sign in with is marked,
       stops the next run and clears with a new key. Every run is the seeded agent
       of the role that owns Building. An edit Claude asks about on Building
       makes the run wait for a person: a yes lets it through, a no is the
       agent's own option and it goes on to its end, nobody answering fails
       the run until a retry asks again, a cancel ends it with the agent's ask
       answered cancelled, and a sandbox killed while its run waits is tried
       again from a fresh clone. Off Building the edit is refused and nobody
       is asked. A run that changed files, Claude's or Codex's, waits again
       before it pushes them: a no keeps them in the sandbox, a cancel ends
       it, and a yes pushes a branch with a token for that repository alone,
       opens one pull request on the stub, links it and moves the task to In
       review, whose run reads its head. Sent back to Building, a run works on
       that head and opens no second pull request. A run stops at its time,
       its steps and its cost, and the server's sandboxes go to each
       workspace in turn. On a project that runs on its own a task moved
       onto Ready reaches Done by verdicts alone, through Design, a review's
       changes and Final check's cleanup: each run is told its step's
       verdicts, changes are pushed with nobody asked, an approval merges the
       commit the review read once its checks pass, the cleanup is a second
       pull request reviewed and merged the same way, then Final check reads
       only, every verdict's comment is on the issue or the pull request in
       order, the labels follow the moves and Done closes the issue. `hold`,
       a verdict the step does not offer, a failing check, a merge GitHub
       refuses, a check that never finishes and a fourth round of changes
       each keep the task where it is. Then a chat: two messages in one
       session, Stop ending an answer and keeping the session, the chat's
       token reading and refused a write, the idle stop and a new session
       told the conversation so far, a chat with the repository, one chat
       sandbox a workspace handed to the chat that waits, and the 20 chats a
       workspace keeps. It puts the server back as it was.
    11. **Browser gate** (`tests/smoke/browser_gate.py`, Playwright): read
       the landing page as a visitor (its three sections, each a header
       link that lands, the questions saying Flowline sets the line, a
       dashed edge only on the chip of a row an agent works, a footer of
       links only, and on a phone one filled button on the first screen and
       a phone's own picture of the board), read the sign-in page's one card
       and its seven solid steps, sign up,
       see setup say that a workspace could not be read, with no form,
       finish setup's one centred card, which draws the seven steps it
       gives every workspace with Design under Building, land on the board
       with the new-task dialog open, create a task from the board and see
       it survive a reload, see each step's header name the role that owns it
       ("Anyone" on a step anyone holds) and no Role column, the header's
       tools on a row of their own at 1440 px and at 1280, New task in ink
       and a field's focus halo, see a moved row travel to its new place and
       stay put under reduced motion, see a phone's rows keep one shape,
       64 px and two lines, swipe one for Move and Done and hold one for the
       step menu, see the Overview's h1 fold into the phone's bar, read the
       task sheet as a document (a 22 px title, notes that grow and render,
       an add row, travel in words) and see a row's title fly to it, open
       the Keyboard sheet with ? and read every
       key under this machine's names, save two filter sets on the board and rename
       one, filter from the Filter popover (every facet with its counts, Role
       among them,
       the keyboard, Due kept on the account, a facet typed into search),
       check the pages read the account once, that a card is the raised
       surface in both themes, that every page draws its text at one of the
       six sizes and every control that draws a box at 28, 32 or 40 px,
       that the Settings window holds its size, nav and title in every
       section, opens from ⌘,, its gear, the workspace menu, ⌘K and an old
       `/workspace?tab=` link, and lets ⌘/ open the chat over it, and that a
       strip that is cut fades on that side, read the Agents page's one bar in
       each of its eight states on a desktop and a phone (its replies stood in,
       since this server cannot run agents), start the agents with a first key and
       with one saved before, find an agent for each role that owns a step, with no
       switch, each with a skill file of its own, edit one, keep the edit while
       another page is open, save it without losing an edit another page
       saved in between, replace it from a file, download it and go back to
       Flowline's version, find the allowed commands under the skill file of each
       role whose runs may change files and of no other, have a joined command
       refused before anything is sent, save two and find them after a reload,
       pick a model from the app's own dropdown, see one
       side at a time on a phone and beside the chat, find the keys, the
       daily limit and Ready for agents on the Agents page's Settings tab,
       where every key button lands with its field open, pause the agents and
       resume them, open a project's own Settings tab from Settings › Projects
       and find its repositories with their switches, Runs on its own, Rename
       and Archive there, name a project's main
       repository, see each role name its agent
       in Settings and the Overview count the week's runs by agent,
       see a row's AI cell drawn dashed while its agent codes a task, open the chat from
       the Chat button in its header, docked beside the page and as a phone's full-height
       sheet, pick one of a fresh chat's three questions into the composer, and see
       "Starting the agent" give way to the answer (stood in),
       and that nothing but AI's work wears a dashed edge, see the
       flow line drawn as one line in the board's order, a side step hung
       under its host and each label at its arc's top, and a step opened
       beside the line, check the flow line page is view only (Set by
       Flowline where Edit was, no Add step, Templates or Tidy, and a step
       opens its work, whose row opens the task sheet), check that
       Settings' roles are read only (Set by Flowline, each
       role beside the steps it owns) and that People's old address opens
       General, see the roadmap open on the weeks that hold
       its work, with no people on its bars, each bar titled, and Today in ink, fit
       it again from an empty window, and read it on a phone as a list by
       week, make an MCP access token on the
       Settings window and see it answer at `/mcp` until it is revoked, then
       read the Overview's sentence and its figures with how each moved on
       last week, one Throughput card and History's cards ending together,
       see the Chat button at the top right of every page's header and no
       standup button, and
       land on GitHub's install redirect against the stub and check the
       page completes it with exactly one callback, see a row's AI chip
       catch up when its sheet finds the run ended, open a coding run on the
       task sheet and see the run's plan and steps arrive (the run's replies
       are stood in, since this server runs no coding agents), add a second project and see a page opened before
       one is picked draw and the board's New task open, make a third from
       the sidebar's + over the roadmap and see it open on the board, open the
       same dialog from ⌘K and Settings › Projects, open Activity by its
       address and see the sidebar's projects, and last sign out and see the
       sign-in page say so, a sign-in refused for too many tries say why and
       for how long, and ⌘K's Sign out leave nothing of the workspace in the
       browser. A failure uploads a screenshot.
    12. Prints the tail of the server's and the stubs' logs, pass or fail.

=== "docs: build"

    `.github/workflows/docs.yml` builds this site with `--strict` on pull
    requests that touch `docs/`, the Jac sources the reference reads, or
    `jac.toml`, and deploys it to GitHub Pages from `dev`. See
    [Writing these docs](docs.md).

## Run the gates yourself

The gates take the server's address and, all but the API and MCP gates, a stub's:

```bash
python3 tests/smoke/github_stub.py 8099 &             # the GitHub stand-in
# export the App variables and the gate knobs the CI job sets, then:
bash tests/smoke/serve.sh                             # the built program, in the background
python3 tests/smoke/api_gate.py        http://127.0.0.1:8000
python3 tests/smoke/webhook_gate.py    http://127.0.0.1:8000 http://127.0.0.1:8099
python3 tests/smoke/automation_gate.py http://127.0.0.1:8000 http://127.0.0.1:8099
python3 tests/smoke/agents_gate.py     http://127.0.0.1:8000 http://127.0.0.1:8099
python3 tests/smoke/mcp_gate.py        http://127.0.0.1:8000

exojac build bridge                                   # one file, dist/bridge-<os>-<arch>
FLOWLINE_BRIDGE=$(ls -d $PWD/dist/bridge-*) \
    python3 tests/smoke/acp_gate.py    http://127.0.0.1:8000 http://127.0.0.1:8099
```

The browser gate needs Playwright and its Chromium once:

```bash
pip install playwright
playwright install chromium
python3 tests/smoke/browser_gate.py http://127.0.0.1:8000 http://127.0.0.1:8099
```

- `serve.sh` starts the first `dist/flowline-*/` it finds, writes
  `serve.log` and `serve.pid`, and takes another port from
  `FLOWLINE_GATE_PORT` and another data directory from `FLOWLINE_GATE_DATA`.
- The agents gate and the coding run gate stop the server and start it again
  with the command in `FLOWLINE_GATE_RESTART` (`bash tests/smoke/serve.sh` in
  CI), so run them where that command works. The coding run gate fails
  without it.
- The gates register accounts of their own on every run. `serve.sh` keeps
  what they write in `.gate-data`, apart from your working data.

## Browser QA by hand

Use `exojac browse` (or Playwright) against a served build.

```bash
exojac browse open http://127.0.0.1:8000/
exojac browse snapshot -i          # what can be acted on, with its refs
exojac browse click @e3
exojac browse errors --clear       # what the page raised, then forget it
```

- Assert on rendered text, not only coordinates. A stale `@eN` ref can produce
  a phantom pass.
- HTML5 drag and drop does not fire from synthetic drags; dispatch a
  `DragEvent` with a `DataTransfer` from `eval` to test the board.
- A route change can remount a page. A test that counts requests (like the
  install completion) must expect the deduplicated count.
