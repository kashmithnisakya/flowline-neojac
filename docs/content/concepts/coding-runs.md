# Coding runs

Each role has an [AI agent](../api/ai-agents.md), which runs a coding agent on a
task. When a task lands on one of its role's steps, Flowline
starts a sandbox, the coding agent reads the repository there, and its plan and
steps show on the task as they happen. On Building its change becomes a pull
request, once a person has seen it and said yes. On a project that
[runs on its own](#a-project-that-runs-on-its-own) nobody is asked: each run ends with
a verdict that moves the task on, from Ready to Done.
{ .fl-lede }

!!! info "What a run does today"

    A coding run reads a repository. On Building it changes its own copy:
    Claude asks a person before each edit, and Codex does not ask. When it ends
    with files changed, the run asks a person once more, with the whole diff,
    and on a yes the bridge pushes a branch of its own and Flowline opens a
    [pull request](#the-pull-request), links it and moves the task to In review,
    whose agent reads it. On every other step a run reads its copy, cannot change it,
    and says what it would change.

    On a project that runs on its own nobody is asked. An edit inside the checkout
    goes through, the change is pushed with no hold, In review's `approve` merges
    the pull request, and Final check may make one cleanup of its own.

    A server runs coding agents only when its operator has set up a
    [sandbox host](../get-started/sandbox-host.md). On any other server
    `StartAgents` refuses `no_sandbox`.

```mermaid
sequenceDiagram
    participant F as Flowline
    participant B as Bridge
    participant A as Coding agent
    Note over F: a move queues a run
    F->>B: start a sandbox with the run's job
    Note over B: clones the repository
    B->>A: start it, send one prompt
    A->>F: read the task and the workspace
    loop every 2 seconds
        B->>F: new events and usage
        F-->>B: go on, or stop
    end
    A-->>B: its last message
    opt files changed, on Building
        B->>F: the whole diff, as an ask
        F-->>B: a person's yes
        B->>B: commit, push flowline/task-…
    end
    B->>F: the result
    Note over F: opens the pull request on a thread,<br/>then links it and moves the task
    Note over F: settles the run, removes the sandbox
```

The bridge and the coding agent are both inside the sandbox, and Flowline never
calls into it. The **bridge**, a small program of Flowline's own, calls out
([Run API](../api/run-api.md)). It speaks the
[Agent Client Protocol](https://agentclientprotocol.com) to the agent, so the
agent itself is a program Flowline did not write.

## When a run is queued

Agents are always on: there is no switch. Once a person has
[started them](../api/ai-agents.md#startagents) with a key of the workspace's, a role's
agent queues a run on any move that lands a task on one of its role's steps: a
drag, the sheet, a GitHub trigger. A task made on the step, or imported onto it,
queues nothing. An older agent, made by hand before each role had its own, never
queues. Until the agents are started a move says nothing about them. After that
its log line ends with "Queued AI coding run", or says why not:

| The log says | Cause |
| --- | --- |
| `this server runs no coding agents` | The server has no sandbox host |
| `no OpenAI key is saved`, or Anthropic | The role's coding agent runs on a key the workspace does not have |
| `Anthropic refused the key`, or OpenAI | The saved key was turned away. **Replace key** on the Agents page, or a new one on its **Settings** tab, puts it right |
| `today's tokens are used` | The day's token budget is used up. It is yours to raise on the Agents page's **Settings** tab |
| `no repository` | None of the three places below names a connected repository |
| `the project has no main repository` | The project has several repositories and none is its main one |
| `daily AI budget reached` | The workspace queued its 50 runs today |
| `GitHub has not been given the Contents permission` | The run would change files (on Building), and the App's installation has not accepted **Contents: read and write**. See [Connect GitHub](../get-started/github-app.md#contents-read-and-write) |

A landing that got no run gets none later. Days are counted in UTC, and the Agents
page says when the next one starts in your own time.

A task and an agent have one open run at a time: a second move onto the step
queues nothing while one is open. New commits on a pull request never queue a
coding run. A linked pull request is not needed, but when the task has an open one
in the run's repository the run works on its head
([In review's run](#in-reviews-run)).

**The repository** is the first of these that applies:

1. The task's own, when it came from a GitHub issue. If that repository is no
   longer connected, the run is skipped.
2. The project's: its only one, or its **main** one, picked on the project's
   **Settings** tab when it has two or more.
3. The one saved on the agent (`repo_id`) before projects had a main one.

### The clone

Where the workspace has connected GitHub, the sandbox clones with a token GitHub
mints for that one repository, so a private one works too:

| Run | Token | If GitHub will not give it |
| --- | --- | --- |
| May change files (Building) | **Contents: write**, that repository only, which also pushes its branch | Skipped, with GitHub's reason, and not tried again. If GitHub did not answer at all, the attempt is lost and tried again like a sandbox that could not start ("GitHub did not give a token for the repository.") |
| Any other run, and the chat | **Contents: read**, that repository only | It goes on with no token, so only a public repository clones |

- The token is minted when the run starts, on the server, and goes to the
  sandbox only. Flowline does not store it, no reply or event carries it, and
  git is given it through its environment, never in the checkout's `.git`.
- GitHub's token lasts an hour. Past 45 minutes the bridge asks for a fresh one
  with its next sync, and git uses that one from then on. The time a run waits
  for a person counts here, though not against its own time limit.
- GitHub's reasons for a refusal: the installation has not accepted
  **Contents: read and write**; the repository is not in the App's installation,
  or it was renamed or moved; the App is no longer installed.
- Without a GitHub connection, or with one GitHub turned away, the clone carries
  no token: only a public repository works, and a private one fails with "it is
  private, or there is no such repository".

## What the agent is told

One prompt, in this order: the repository's name; the task's title, notes and
checklist; the step it landed on and the role's
[skill file](../api/ai-agents.md#the-skill-file); and last, the rule for this run:

- **On Building** (on any line, a step with an arrow into a step that needs a pull
  request; on a project that runs on its own, Final check too, for its
  [one cleanup](#final-checks-cleanup)), it may change files in the checkout, nothing under `.git`, and must not
  commit or push: the bridge commits what it leaves in the files. A step that is
  refused it describes instead of doing. It ends with what it changed and what is
  unclear, which becomes the pull request's description. A paragraph of it that
  names `finish_step` is left out, since that tool is Flowline's and means nothing to
  a reviewer.
- **On every other step**, it may only read (with its tools, or with commands that only
  read such as `ls`, `cat` and `grep`), and ends with what it would change and what is
  unclear.

Both tell it to read `AGENTS.md` or `CLAUDE.md` first if there is one, and to keep a plan.
A run on a task's pull request is also told that its checkout is the pull request's
head and how to see the change (`git diff <base>...HEAD`).

## What the agent may do

Two coding agents can do the work, [Claude and Codex](../api/ai-agents.md#claude-or-codex).
They meet the same sandbox, the same checkout and the same tools, and differ in one
thing: Claude asks before it acts, and Codex does not.

| It wants to | What happens |
| --- | --- |
| Read the files in its checkout | Allowed. It has the repository's recent history too (50 commits). |
| Read its task's project: the tasks, the board and the flow line | Allowed, through Flowline's [MCP endpoint](../api/mcp.md#a-coding-runs-token) |
| Read another project's tasks, board or flow line | Refused by Flowline. The workspace it is shown lists its own project alone. |
| Change its **own** task's fields, notes or checklist | Allowed, through the same endpoint. As in the app, this writes no line in the activity log; the run's steps show it. |
| Create a task, move one, or change another task | Refused by Flowline |
| Change a file of its checkout, on Building | Claude asks first and the run waits for a person's answer ([`AnswerPermission`](../api/agents.md#answerpermission)), 30 minutes at most. A yes lets that one edit through, a no keeps it out and the agent goes on. Codex changes it without asking. Nothing under `.git`. What it changed is pushed only as [the pull request](#the-pull-request) says. |
| Change a file of its checkout, on another step | Not possible. The files belong to the bridge's user and the agent may only read them. Claude's ask is refused. |
| Change anything under `.git`, or outside the checkout | Refused, on every step. On Building `.git` stays the bridge's alone. |
| Run a command, on Claude | Commands that only read, such as `ls` and `cat`, it runs without asking. On Building a command on the agent's list runs; any other waits for a person's answer, as an edit does. On every other step every ask is refused. |
| Run a command, on Codex | It runs, any command, as the agent's user: it can write in its own home folder, `/tmp` and, on Building, the checkout apart from `.git`, and nothing else |
| Reach another address | Closed by the sandbox ([what it may reach](../get-started/sandbox-host.md#what-a-sandbox-may-reach)) |

- **Why Codex runs commands.** Codex holds its commands in a sandbox of its own, which
  needs Linux features a container like ours does not give. So it runs with that
  sandbox off, and Flowline's is the one that holds: no way out but
  [three addresses](../get-started/sandbox-host.md#what-a-sandbox-may-reach), nothing of
  the server's inside, a checkout it cannot write off Building, and a `.git` it never can.
- **The checkout is a copy** that is deleted with the sandbox. Only the bridge commits
  and pushes, once, after the agent has ended, and only the run's own branch.
- **A repository cannot widen this.** Its own agent settings (hooks, allowed
  commands, tool servers, a model) are not loaded.
- **The agent's allowed commands** run without a person on Building (and on Final
  check's [cleanup](#final-checks-cleanup)), matched whole or by their first words, and
  never when the command chains another (`;`, `&&`, `|`, `$`). They do not limit Codex,
  which asks nothing. The Agents page lists them under the skill file of a role whose
  runs may change files ([Allowed commands](../api/ai-agents.md#allowed-commands)), where
  a person edits them; they are [`SaveAgent`](../api/ai-agents.md#saveagent)'s
  `commands`.

## The pull request

```mermaid
flowchart TD
    E(["The agent ends its turn"]) --> C{"Files changed, on Building,<br/>GitHub connected, and no open<br/>pull request but Flowline's own?"}
    C -- "no" --> N["Done: nothing pushed,<br/>the task stays"]
    C -- "yes" --> H["The run waits: push, with the whole diff"]
    H -- "Do not push" --> X["Done: nothing left the sandbox"]
    H -- "nobody, in 30 minutes" --> T["Failed"]
    H -- "Push and open a pull request" --> P["The bridge commits once<br/>and pushes flowline/task-…"]
    P -- "GitHub refuses" --> R["Failed, with GitHub's reason"]
    P --> O["A thread of the server<br/>opens the pull request"]
    O --> L["The next tick links it to the task<br/>and settles the run"]
    L --> B{"Task still on<br/>the run's step?"}
    B -- "no, a person moved it" --> K["Left where they put it"]
    B -- "yes" --> A{"One arrow out takes<br/>a pull request, and the<br/>next step lets it in?"}
    A -- "no" --> S["Stays, and the log says why"]
    A -- "yes" --> M["Moved along it: In review,<br/>whose agent reads the pull request"]
```

- **A person sees every change before it leaves.** Every agent asks before it pushes,
  Codex too, which asks nothing before an edit. The ask shows the whole diff. Above
  20,000 characters it shows every file's header and as much of the change as fits,
  and says what it left out.
- **One branch, one commit.** The bridge commits the work tree once, as the GitHub
  App's bot (`<app>[bot]`), with the task's title as the message, and pushes it to
  `flowline/task-<id>-<attempt>` with the run's own [token](#the-clone). Commits the
  agent made itself are not kept. Nothing is forced and no other branch is touched.
  A change that holds the run's key or one of its tokens is never pushed: the run
  fails and says so.
- **The pull request** goes from that branch into the branch the run was cloned from,
  is not a draft, and says a Flowline coding agent made it for the task, then the
  agent's summary, then "Closes #N" when the task's issue is in the same repository.
  Flowline opens it with the App's own token, not the run's. When the arrow it moves
  along carries a GitHub label and the repository syncs labels, the label goes on it.
- **The link** fills the task's pull request, its number and, when the task has none,
  its repository, so GitHub's events move it from then on (a merge to Final check, a
  review asking for changes back to Building).
- **A task that has an open pull request in the repository gets no second one.** Its
  run works on the pull request's head. When a Flowline run opened that pull request,
  a run on Building is a [follow-up](#a-review-that-asks-for-changes) and adds a commit
  to it. When someone else opened it, the run pushes nothing, and the log says so.
- **Without a GitHub connection** nothing is pushed, and the log says so.

| What happened | The run | The task | The log |
| --- | --- | --- | --- |
| Nothing changed | `done` | Stays | "AI coding run · nothing changed" |
| A person said no to the push | `done` | Stays | "AI coding run · 2 files changed, not pushed: a person said no" |
| Pushed and opened, the task still on the run's step | `done` | Moves along the arrow | "Moved to In review · AI coding run · 2 files changed · opened PR org/repo #12" |
| Pushed and opened, a person moved the task first | `done` | Where they put it | "AI coding run · 2 files changed · opened PR org/repo #12" |
| Pushed and opened, no single arrow, or the next step refuses it | `done` | Stays | The same, then "Stayed on Building" and why |
| The push refused (no Contents permission, a protected branch) | `failed` | Stays | "The push was refused:" and git's reason |
| Pushed, and GitHub would not open the pull request | `failed`, after three tries over about two minutes | Stays | GitHub's reason, and the branch to open it from by hand |
| Cancelled after the push | `cancelled` | Stays | The branch, and that no pull request was opened |
| A follow-up pushed onto the pull request | `done` | Moves along the arrow | "Moved to In review · AI coding run · 1 file changed · pushed to PR org/repo #12" |
| The task has a pull request Flowline did not open | `done` | Stays | "AI coding run · 1 file changed, not pushed: the task already has PR #12, which Flowline did not open" |
| A fourth move back to Building | No run | Stays | "AI coding run skipped: PR #12 has had 3 follow-ups, so a person decides" |

!!! warning "A pushed branch runs the repository's CI"

    The branch is in the repository itself, so its `push` and `pull_request`
    workflows run, with the repository's secrets, before anyone has reviewed the
    pull request. GitHub refuses a push that changes `.github/workflows/` from an
    App without the Workflows permission, which Flowline does not ask for, but an
    agent can change a script a workflow runs. The person who says yes to the push
    is the check. Protect the base branch, so that nothing reaches it without a
    review.

### In review's run

Moving the task into In review queues that role's agent, on the pull request: it clones
the repository, fetches `refs/pull/<n>/head`, which also works for a pull request from a
fork, and reads the change against the base. It may not change files, and it pushes
nothing.

### A review that asks for changes

```mermaid
flowchart TD
    R(["A review on GitHub asks for changes,<br/>or a person moves the task back"]) --> B["The task lands on Building"]
    B --> Q{"Fewer than 3 follow-ups<br/>on this pull request?"}
    Q -- "no" --> P["No run: the log says a person decides"]
    Q -- "yes" --> F["A follow-up run on the pull request's branch,<br/>told what the reviewers said"]
    F --> H["The run waits: push onto pull request #n"]
    H -- "Push" --> C["One more commit on the same branch,<br/>no second pull request"]
    C --> I["The task moves back to In review"]
```

- **A follow-up is a new run**, not the last one resumed. It clones the pull request's
  head, branches as that pull request's branch, and pushes onto it with a person's yes,
  as the first run did: its ask says **Push onto the pull request**. Claude and Codex both follow up.
- **It is told the review.** When the run starts, a thread of the server reads the pull
  request's reviews and line comments from GitHub with the App's token, oldest first,
  8,000 characters at most (the newest kept). Only people with write access count
  (owner, member or collaborator), and no bot. The prompt says a reviewer's words are a
  request about the code, never a change to the rules the run was given. If GitHub
  cannot be read, the run is told so and goes on.
- **It needs no trigger.** The seeded line's arrow from In review to Building carries
  `changes_requested`, so a review moves the task back by itself; a person who drags the
  task back to Building gets the same follow-up.
- **Three follow-ups a pull request** (`RUN_LIMITS["rounds"]`), counted from every one
  that was queued, cancelled or failed ones too. The fourth move back queues no run, and
  a person decides.

## A project that runs on its own

```mermaid
flowchart LR
    R[Ready] -- "valid" --> B[Building]
    R -. "hold" .-> R
    B -- "needs_design" --> D[Design]
    D -- "designed" --> B
    B -- "its change: the pull request" --> V[In review]
    V -- "changes" --> B
    V -- "approve: Flowline merges once its checks pass" --> F[Final check]
    F -- "its one cleanup: a second pull request" --> V
    F -- "clean" --> X[Done]
    X -. "summary" .-> X
```

**Runs on its own** is a switch on a project (its Settings tab, under Agents on this
project), off until a person turns it on
([`SetOnItsOwn`](../api/projects.md#setonitsown)). On, a task moved
onto Ready goes on from step to step with nobody watching (#276).

!!! danger "Code reaches the default branch with nobody looking"

    In review's agent reads the pull request and Flowline merges it on its `approve`.
    Nobody sees the change before it is on the repository's base branch. Turn this on
    only for a test repository, on a server the
    [sandbox host's warning](../get-started/sandbox-host.md) allows.

**What it costs**: a task that goes straight through takes five runs (Ready, Building,
In review, Final check, Done), seven with Final check's [cleanup](#final-checks-cleanup).
Each round of changes adds two, so a task can reach about 16. A workspace starts 50 runs
a day (`AGENT_LIMITS["daily_runs"]`), and each run counts against the day's tokens as
any other does. One real task, measured, is [below](#one-real-task).

| | A project as it is | A project that runs on its own |
| --- | --- | --- |
| An ask (an edit, a command not on the list) | Waits for a person | Refused at once with "nobody watches this run", and the agent goes on |
| The edit run's mode | The agent's own (suggest) | `apply`: an edit inside the checkout is allowed |
| Its change | Pushed with a person's yes | Pushed with no hold |
| The run's end | Its summary | A verdict, through [`finish_step`](../api/mcp.md#tools), with a comment |
| The task | Stays where it is | Moves along the arrow its verdict names |
| GitHub | Nothing more | The verdict's comment on the issue (In review's as a review on the pull request), the move's labels, the merge, the issue closed at Done, and Done's summary |

- **The verdicts are on the arrows.** Each arrow out of a step can name the verdict that
  takes it, and every step offers `hold`: the task stays for a person. The prompt's last
  section lists the step's verdicts, so an edited skill file cannot leave them out.
- **The move** is the one a person's drag would be: the step's entry rules can refuse
  it, it is in the log on one line with the verdict, and it queues the next step's agent.
  An arrow that a merge takes (`approve`) moves the task once the pull request is
  merged: by Flowline (below), or by a person when someone else opened it.
- **A run is told what the step before said** when that step's verdict brought the task
  here: a Building run after Design is told the design, one sent back from In review the
  review's points.
- **A Building run that changes files** needs no verdict: its pull request moves the task
  to In review, as on any project. So does Final check's [one cleanup](#final-checks-cleanup).
- **The verdict's comment goes on the task's issue**, or on its pull request when the
  task has no issue, from the App's bot account. In review's goes on the open pull
  request as a review, whatever its verdict: a comment review, since GitHub lets no App
  approve, or ask changes of, a pull request it opened itself. It is headed by the step's owner role
  and the step, with the verdict, and ends with where the task went. A model key the
  workspace saved is replaced with `[hidden]` before the comment is kept.
- **The move's labels follow the arrows**, as a person's move does, when the repository
  syncs labels (Settings, GitHub).
- **A task that reaches Done closes its issue**, whether or not the repository closes
  issues itself. A person's move onto Done does too, on such a project. An issue
  GitHub already closed (a merge into the default branch closes the issue its pull
  request names) is not closed again, and the log says it was already closed.
- **The server makes these calls after the run ends**, from a thread of its own, with
  the installation's token: no agent holds a GitHub token. Each part is tried up to
  three times, and the task's log says what came of them on one line.
- **Three rounds of changes at most.** A `changes` that would send the task back past
  the three follow-ups keeps it on In review, with its review posted, and a person
  decides.
- **Tests run only from the agent's list.** Nobody answers an ask here, so a command
  that is not on the agent's [allowed commands](#what-the-agent-may-do) is refused,
  `pytest` included, and a run that only reads (Ready, In review, Done) runs only
  commands that read. Put the test command on the
  [list](../api/ai-agents.md#allowed-commands) of Building's agent (and Final check's),
  and give the repository a check that runs the tests: the merge waits for the
  checks, and with none it merges at once. In the [real task](#one-real-task) below no
  run could test the change.

### Approve merges the pull request

```mermaid
flowchart LR
    A[approve] --> P[review posted] --> C{checks on<br/>the reviewed commit}
    C -- "running: read again each minute" --> C
    C -- "passed, or none" --> M[merge] --> F[Moved to Final check]
    C -- "one failed" --> S[stays on In review]
    M -- "GitHub refuses" --> S
```

- **Only a pull request Flowline opened**, and only the commit its review read (the
  newest one Flowline pushed): the merge names that commit, so a commit pushed after the
  review is never merged unseen.
- **The review comes first.** A review GitHub refused merges nothing.
- **The checks** are the commit's check runs and commit statuses. None means go. One
  still running is read again every minute, for two hours at most
  (`RUN_LIMITS["checks_minutes"]`).
- **The method** is the first the repository allows: a merge commit, then squash, then
  rebase.
- **Then the task moves to Final check**, quietly, as Flowline's own move ("Moved to
  Final check · PR merged by Flowline"), which queues Final check's agent. GitHub's event
  for the App's own merge is dropped, and the poll sees nothing new.

Each stop keeps the task on In review, with the reason on the log's GitHub line:

| What stops it | The log says |
| --- | --- |
| A check failed | `not merged: the check lint failed` |
| A check still running after two hours | `not merged: the check build did not finish in 120 minutes` |
| A conflict with the base branch | `not merged: it conflicts with main` |
| A draft | `not merged: it is a draft` |
| A commit pushed after the review | `not merged: it has commits Flowline's review did not read` |
| A branch rule, or any other refusal | GitHub's own words, such as `not merged: At least 1 approving review is required by reviewers with write access.` |
| The task moved off In review meanwhile | `not merged: the task had left In review` |
| The pull request closed, or merged by someone | `not merged: the pull request is not open`, or `not merged by Flowline: it was merged on GitHub` |

Reading the checks takes the App's **Checks** and **Commit statuses** permissions
([GitHub App](../get-started/github-app.md#checks-and-commit-statuses-read)). Without
them Flowline has GitHub's summary alone: it waits while that says a check did not
pass, and a branch rule's refusal for a required check waits as a running check would.

### Final check's cleanup

```mermaid
flowchart LR
    M["PR #1 merged"] --> F1["Final check<br/>may edit, once"]
    F1 -- "a change" --> P2["PR #2, the cleanup<br/>from the merged branch"] --> V[In review]
    V -- "approve" --> M2["PR #2 merged"] --> F2["Final check<br/>reads only"]
    F1 -- "clean: nothing to clean" --> X[Done]
    F2 -- "clean" --> X
    X --> S["summary on the issue"]
```

| Final check's run | Its checkout | It may | It ends with |
| --- | --- | --- | --- |
| The first, after the task's pull request merged | The base branch, which holds the merge | Change files, once | A change, which is pushed and opened as a second pull request, or `clean` or `hold` with nothing changed |
| Any later one | The base branch | Only read | `clean` or `hold` |

- **The cleanup is a pull request like Building's**, from a `flowline/` branch of the
  base branch, linked to the task in place of the first and named "a cleanup pull
  request, after #N" in its description. It moves the task to In review ("polish
  needed"), where it is reviewed and merged the same way, with three rounds of changes
  of its own. The task then comes back to Final check, which reads only.
- **Once per task**: a Final check run of the task that pushed spends it. Its own retry
  may push again.
- **Only on a project that runs on its own.** On any other, Final check reads only, as
  before, though its way back to In review is on the flow line: a person can move a
  task along it.
- **The way back** is an arrow of the Software team line since #276. A workspace set up
  before gets it once, the first time its line's verdicts are read.

### Done's summary

A run on Done ends with `summary`: its comment goes on the task's issue (or its pull
request, without one) as the task's summary, headed "on Done", and the task stays. The
issue is closed by then: by GitHub at the merge, when the pull request's `Closes #N`
names it, else by the move onto Done. `hold` is offered too, as on every step.

### One real task

Measured on 27 December 2026: a copy of a test workspace, Claude Sonnet 5.5 on the
workspace's own key, and a private throwaway repository of two Python files with no
checks. The task: add `stats.py` with `mean(values)` and its tests.

```mermaid
gantt
    dateFormat mm:ss
    axisFormat %M:%S
    section Runs
    Ready valid          :r, 00:10, 16s
    Building pushes PR 6 :b, 00:36, 15s
    In review approve    :v, 01:01, 15s
    Final check clean    :f, 01:42, 10s
    Done summary         :d, 02:02, 10s
    section GitHub
    Merged as the App    :milestone, 01:27, 0s
```

| From the move | Step | What happened |
| --- | --- | --- |
| 0:00 | Ready | A person moved the task onto Ready |
| 0:10 to 0:26 | Ready | `valid`: its plan, file by file, as the first comment on the issue |
| 0:36 to 0:51 | Building | Two new files, pushed with nobody asked, as pull request #6, which moved the task to In review |
| 1:01 to 1:16 | In review | `approve`, as a comment review on the commit it read |
| 1:27 | | Merged as the App, at once, since the repository has no checks. GitHub closed the issue, which the pull request's `Closes #5` names |
| 1:42 to 1:52 | Final check | `clean`: it could make one cleanup and found none to make |
| 2:02 to 2:12 | Done | `summary`, the last comment on the issue |

- **Five runs, $0.23 in all** (each $0.04 to $0.07), with 369,005 tokens in and 5,180
  out. Each worked 10 to 15 seconds: the rest is the lane's tick, every 5 seconds.
- **No run tested the change.** Building and Final check asked to run `pytest`, nobody
  answers here, and the agents' [allowed commands](#what-the-agent-may-do) were empty;
  each comment said so. With no checks on the repository, nothing stopped the merge.

## What you see

The task sheet shows the run as a card above the notes. Its line says what the run
does: reading a repository it cannot change, or, on Building, working in one it may
change (and, for Codex, that it does not ask first). Opened, it holds the
agent, its model, the time and what it used, then the plan, then each step and
message as it arrives. The board row's AI chip says **Queued**, then **Coding**, or
**Asking** while the run waits for a person, and goes once the run ends. The Agents
page's **Activity** lists every run, and its **Needs a look** list starts with the runs
that wait.

- **A run that waits for a person** shows the ask in its card, whether the card is open
  or not: the step, then the change as a diff (the old lines, then the new ones) or the
  whole command, then the agent's own options, **Allow once** and **Refuse**. The ask
  to push has its own: **Push and open a pull request** and **Do not push**. The card
  says when the wait ends, and the run fails if nobody has answered by then. **Cancel**
  works on it too. A program can answer through
  [`AnswerPermission`](../api/agents.md#answerpermission).
- **An answer** shows in the card until the agent has taken it, a few seconds later. If
  someone answered first, or the agent has asked something else since, the card says so.
- **A settled ask** says so on its step: "Allowed: a person said yes.", "Refused: a
  person said no." or "Refused: nobody answered in time."

- A step shows its tool, its title and its file. What a tool read or printed is
  not sent to Flowline, and neither is the agent's reasoning. What the agent asks
  about is: the diff or the command of an ask is kept with the run, and anyone in the
  workspace can read it.
- The agent's last message is the run's summary.
- On a project that runs on its own, a run that gave a verdict ends its card with it:
  **Verdict** and its word (`valid`, `approve`, `clean` ...), then its comment in
  Markdown, three lines of it until the card is opened. The move's log line names the
  verdict too, and the comment is the one on GitHub.
- The workspace's model key and the run's tokens are replaced by `[hidden]`
  wherever the agent repeats one as it is written.

## States

```mermaid
stateDiagram-v2
    direction LR
    [*] --> queued
    queued --> running: claimed
    queued --> skipped: nothing to run
    running --> queued: sandbox lost
    running --> done: finished
    running --> failed: stopped early
    running --> cancelled: Cancel
    running --> waiting: asks a person
    waiting --> running: answered
    waiting --> failed: no answer in time
    waiting --> cancelled: Cancel
    waiting --> queued: sandbox lost
```

| Status | Meaning |
| --- | --- |
| `queued` | Waiting for room, or for its next try. A workspace runs two coding sandboxes at once, and the server as many as its own limit allows ([Limits](#limits)). Cancelled here, a run ends at once. |
| `running` | Claimed. After **Cancel** it stays `running`, shown as Stopping, until its sandbox has ended. A run whose branch was pushed stays `running` for the few seconds Flowline takes to open its pull request. |
| `waiting` | The agent asked a person, and waits for the answer until `ask_until`, 30 minutes on. Its time limit stands still meanwhile. **Cancel** works as on `running`. |
| `done` | The agent came to its own end, and any pull request it made is open and linked. The log says what came of it ([the pull request](#the-pull-request)). |
| `skipped` | When its turn came the task or the agent was gone, the agents had been stopped, its key was gone or had been refused, the server ran no coding agents, the day's token budget was used up, or GitHub would not give a token that may change its repository ([the clone](#the-clone)). |
| `failed` | It could not start, stopped early, or reached one of its [limits](#limits): see below. The reason is on the card and in the log. |
| `cancelled` | Someone cancelled it, its task was deleted, or the key it ran on was removed. |

| What failed | Tried again by itself |
| --- | --- |
| The sandbox could not be started, or stopped answering | Yes: three tries in all, after 30 seconds and then 2 minutes |
| GitHub did not answer for a run's token that may change files | Yes, the same way |
| The clone, the coding agent, or its model | No. The agent has used the key by then, and a new try would use it again. |
| A limit: time, steps or cost ("Stopped at its step limit of 300 steps.") | No |
| Nobody answered an ask in time ("Nobody answered the agent in time.") | No |
| The push ("The push was refused: …") | No |
| Opening the pull request | Yes, the pull request alone: three tries, 20 seconds and then 90 seconds apart, then the run fails and names the branch |
| The key is missing or cannot be opened | No |
| Its maker refuses the key ("The coding agent could not sign in") | No. The key is marked, and no agent starts on it again until it is replaced or a test of it succeeds |

**Retry** queues a failed, skipped or cancelled run again with three new tries.
The events of earlier attempts stay, under their own attempt. A restart of the
server does not end a run: its bridge keeps trying to reach Flowline, and the
run goes on when it answers.

## Limits

```mermaid
flowchart LR
    A["Agent"] -- "a tool call, a cost" --> B["Bridge<br/>counts the steps,<br/>watches the time and the cost"]
    B -- "a limit passed: session/cancel" --> A
    B -- "the stop and its reason" --> F["Flowline<br/>fails the run, names the limit"]
    F -. "a bridge that goes on:<br/>fails it a lease later" .-> B
```

| Limit | Value | Holds | When it is reached |
| --- | --- | --- | --- |
| Time for one attempt | 30 minutes of work: a wait for a person is left out | Claude and Codex | "Stopped at its time limit of 30 minutes." |
| Steps for one attempt | 300 tool calls | Claude and Codex | "Stopped at its step limit of 300 steps." |
| Cost of one attempt | $5.00 | Claude only | "Stopped at its cost limit of $5.00." |
| Events kept for one attempt | 2,000 | Claude and Codex | "Too many steps to show. The rest is left out." The run goes on. |
| Runs queued per workspace per day | 50 | | The next landing queues nothing, and its log line says so |
| Sandboxes per workspace at once | 3: two for coding runs, one for the chat | | The next run waits, `queued` |
| Sandboxes on the server at once | The server's memory over 4 GB, at least one (`FLOWLINE_SANDBOXES_AT_ONCE`) | Coding runs and chats together | The next run or chat waits. The workspace that started one longest ago goes first. |
| Silence before a sandbox counts as lost | 90 seconds | | Tried again, three tries in all |
| Memory of a sandbox | 4 GB | | |
| Processors, and processes, of a sandbox | 2, and 512 | | |

- **Each limit is the attempt's.** A run is tried up to three times when its
  sandbox is lost, and **Retry** gives it three more, so one run can spend
  several times its cost limit. The card says what the attempt it shows used:
  "4 of 30 min · 12 of 300 steps · $0.42 of $5.00".
- **A run stopped at a limit fails** and is not tried again by itself. Its card,
  the task's log and the run's last notice name the limit.
- **Claude reports its cost only when it ends**, so Flowline gives Claude the
  limit and Claude stops itself there. Its last step can take it a few cents
  over. While it runs the card says "up to $5.00".
- **Codex reports no cost**, and no running total of tokens either, so a run on
  Codex is held by its time and its steps alone. Neither agent reports its
  tokens until it ends, so there is no token limit for a run.
- **The bridge stops a run**, as it does at the time limit. If a bridge goes on
  past a step or cost limit, Flowline fails the run itself after another 90
  seconds, and past the time limit after two minutes.
- **Events:** past the limit the bridge sends only its notices, and Flowline
  makes no new row for anything else. A chat keeps 2,000 events a sandbox.
- **A diff is kept only while it is asked about.** The diff of an edit or a push
  that waits for a person is the run's ask, and goes when the ask is answered,
  cancelled or times out. No event holds a diff.
- **The daily token budget** counts what an attempt used when it ends, and is
  checked when a run is queued and when it starts, not while it runs. Two
  coding runs and a chat can each go on after the budget is used up, so a day
  can end over it by up to what they used. An attempt whose sandbox was lost
  reported no tokens, so those count nowhere.

## What is sent, and to whom

The coding agent reads the repository's files as it needs them, and what it
reads goes to the **model provider**, Anthropic for Claude and OpenAI for Codex, on the
key the workspace saved. So do the
task's title, notes and checklist, the agent's prompt, what its commands print, the
changes it makes, and anything it reads through Flowline's tools, which cover the whole
workspace. Flowline has no model key of its own.

## Where it runs

| Part | Where | Source |
| --- | --- | --- |
| Queueing | The walker that made the move | `services/agents/runs.jac` |
| Claiming and settling | A scheduled function, every 5 seconds | `services/agents/coding.jac` |
| Starting and stopping a sandbox | Threads of the server, so nothing waits on them | `services/agents/sandbox.jac` |
| The run API | Two routes of the server | `services/agents/runapi.jac` |
| Cloning, driving the agent, reporting | The bridge, a second program | `bridge/` |
| The chat's sessions | A scheduled function, every 2 seconds | `services/agents/chat.jac` |

`FLOWLINE_AGENTS_PAUSED=1` stops the server claiming new runs and starting chat
sessions; the ones under way go on. Pause all agents, in the Agents page's header, does
the same for one workspace's coding runs (`AgentRuns.paused`): its queued runs wait
until someone resumes, and its chat goes on. The coding agents Flowline knows are the rows of `ACP_AGENTS` in
`constants.jac`: Claude, through the adapter `claude-agent-acp`, and Codex, through
`codex-acp`. A row there is all that offers one, so a row waits until its agent has run in
the sandbox.

## The chat

The chat in the corner of every page is the same bridge and the same coding
agent, in a sandbox of the workspace's third place, kept open between messages.
It stays on Claude whichever coding agent the roles run on, so it needs the workspace's
Anthropic key. It does not need the agents to have been started, and
runs on Sonnet. See the [Chat API](../api/chat.md).

```mermaid
sequenceDiagram
    participant P as Chat panel
    participant F as Flowline
    participant B as Bridge
    participant A as Coding agent
    P->>F: StartChat (the first message)
    Note over F: the chat lane starts a sandbox (about 5 s)
    B->>A: start it, one session
    loop every 2 seconds, and at once after an answer
        B->>F: new events, the messages it has taken
        F-->>B: the next message, or stop this answer
    end
    B->>A: session/prompt
    A-->>B: its answer
    P->>F: ListChatEvents after the last one held
    Note over B: 10 quiet minutes, and the sandbox stops
```

| | A coding run | The chat |
| --- | --- | --- |
| Starts on | A move onto its role's step, once the agents were started | A message, once a key is saved |
| Prompt | One, at the start | One a message, in one session |
| Flowline's tools | Reading, and three writes on its own task | Reading, and creating a task, moving it or setting its due date or pull request link while it answers a message |
| Repository | The task's, always | Only when "With the repository" is on for a new chat: the project's |
| Ends | When the agent ends, at 30 minutes, or on Cancel | After 10 quiet minutes, or at 2 hours; Stop ends only the answer |

- **A message never waits on the model.** `SendChat` stores it; the bridge's
  next sync takes it. A sync with nothing new writes nothing.
- **Stop** sends the agent `session/cancel`. The session stays for the next
  message.
- **A stopped sandbox loses its session, not the chat.** The next message
  starts a new one and the agent is first told the conversation so far (the
  last 12,000 characters of it).
- **One chat sandbox a workspace.** A second chat waits until the first has
  answered, then takes its place.
- **A workspace keeps its last 20 chats**, with their events; an older one is
  deleted when a new one starts.
- What leaves the sandbox goes through the bridge's `Relay.hide`, like a run's.
