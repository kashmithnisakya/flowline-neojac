# Coding runs

Each role has an [AI agent](../api/ai-agents.md), which runs a coding agent on a
task. When a task lands on one of its role's steps, Flowline
starts a sandbox, the coding agent reads the repository there, and its plan and
steps show on the task as they happen.
{ .fl-lede }

!!! info "What a run does today"

    A coding run reads a repository and says what it would change, file by
    file. On Building it may change its own copy: Claude asks a person first,
    and Codex does not ask. The card a person answers from on the task sheet, a
    pushed branch and a pull request are planned and **not built**
    ([the plan](https://github.com/kashmithnisakya/flowline-neojac/issues/117)).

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
    B->>F: the result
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
| `Anthropic refused the key`, or OpenAI | The saved key was turned away. **Replace key** on the Agents page, or a new one in **Settings**, **AI**, puts it right |
| `today's tokens are used` | The day's token budget is used up. It is yours to raise in **Settings**, **AI** |
| `no repository` | None of the three places below names a connected repository |
| `the project has no main repository` | The project has several repositories and none is its main one |
| `daily AI budget reached` | The workspace queued its 50 runs today |
| `GitHub has not been given the Contents permission` | The run would change files (on Building), and the App's installation has not accepted **Contents: read and write**. See [Connect GitHub](../get-started/github-app.md#contents-read-and-write) |

A landing that got no run gets none later. Days are counted in UTC, and the Agents
page says when the next one starts in your own time.

A task and an agent have one open run at a time: a second move onto the step
queues nothing while one is open. New commits on a pull request never queue a
coding run. A linked pull request is not needed.

**The repository** is the first of these that applies:

1. The task's own, when it came from a GitHub issue. If that repository is no
   longer connected, the run is skipped.
2. The project's: its only one, or its **main** one, picked in **Settings**,
   **Projects** when it has two or more.
3. The one saved on the agent (`repo_id`) before projects had a main one.

### The clone

Where the workspace has connected GitHub, the sandbox clones with a token GitHub
mints for that one repository, so a private one works too:

| Run | Token | If GitHub will not give it |
| --- | --- | --- |
| May change files (Building) | **Contents: write**, that repository only | Skipped, with GitHub's reason, and not tried again. If GitHub did not answer at all, the attempt is lost and tried again like a sandbox that could not start ("GitHub did not give a token for the repository.") |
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
  request), it may change files in the checkout, nothing under `.git`, and must not
  commit or push. A step that is refused it describes instead of doing. It ends with
  what it changed and what is unclear.
- **On every other step**, it may only read (with its tools, or with commands that only
  read such as `ls`, `cat` and `grep`), and ends with what it would change and what is
  unclear.

Both tell it to read `AGENTS.md` or `CLAUDE.md` first if there is one, and to keep a plan.

## What the agent may do

Two coding agents can do the work, [Claude and Codex](../api/ai-agents.md#claude-or-codex).
They meet the same sandbox, the same checkout and the same tools, and differ in one
thing: Claude asks before it acts, and Codex does not.

| It wants to | What happens |
| --- | --- |
| Read the files in its checkout | Allowed. It has the repository's recent history too (50 commits). |
| Read the workspace's tasks, board and flow line | Allowed, through Flowline's [MCP endpoint](../api/mcp.md#a-coding-runs-token) |
| Change its **own** task's fields, notes or checklist | Allowed, through the same endpoint. As in the app, this writes no line in the activity log; the run's steps show it. |
| Create a task, move one, or change another task | Refused by Flowline |
| Change a file of its checkout, on Building | Claude asks first and the run waits for a person's answer ([`AnswerPermission`](../api/agents.md#answerpermission)), 30 minutes at most. A yes lets that one edit through, a no keeps it out and the agent goes on. Codex changes it without asking. Nothing under `.git`, and nothing is pushed. |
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
- **The checkout is a copy** that is deleted with the sandbox, and nothing pushes yet.
- **A repository cannot widen this.** Its own agent settings (hooks, allowed
  commands, tool servers, a model) are not loaded.
- **The agent's allowed commands** run without a person on Building, matched whole or by
  their first words, and never when the command chains another (`;`, `&&`, `|`, `$`).
  They do not limit Codex, which asks nothing.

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
  whole command, then the agent's own options, **Allow once** and **Refuse**. The card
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
| `queued` | Waiting for room, or for its next try. A workspace runs two coding sandboxes at once. Cancelled here, a run ends at once. |
| `running` | Claimed. After **Cancel** it stays `running`, shown as Stopping, until its sandbox has ended. |
| `waiting` | The agent asked a person, and waits for the answer until `ask_until`, 30 minutes on. Its time limit stands still meanwhile. **Cancel** works as on `running`. |
| `done` | The agent came to its own end. The log says "AI coding run · nothing changed". |
| `skipped` | When its turn came the task or the agent was gone, the agents had been stopped, its key was gone or had been refused, the server ran no coding agents, the day's token budget was used up, or GitHub would not give a token that may change its repository ([the clone](#the-clone)). |
| `failed` | It could not start, stopped early or ran out of time: see below. The reason is on the card and in the log. |
| `cancelled` | Someone cancelled it, its task was deleted, or the key it ran on was removed. |

| What failed | Tried again by itself |
| --- | --- |
| The sandbox could not be started, or stopped answering | Yes: three tries in all, after 30 seconds and then 2 minutes |
| GitHub did not answer for a run's token that may change files | Yes, the same way |
| The clone, the coding agent, or its model | No. The agent has used the key by then, and a new try would use it again. |
| The time limit | No |
| Nobody answered an ask in time ("Nobody answered the agent in time.") | No |
| The key is missing or cannot be opened | No |
| Its maker refuses the key ("The coding agent could not sign in") | No. The key is marked, and no agent starts on it again until it is replaced or a test of it succeeds |

**Retry** queues a failed, skipped or cancelled run again with three new tries.
The events of earlier attempts stay, under their own attempt. A restart of the
server does not end a run: its bridge keeps trying to reach Flowline, and the
run goes on when it answers.

## Limits

| Limit | Value |
| --- | --- |
| Runs queued per workspace per day, reviews included | 50 |
| Sandboxes per workspace at once | 3: two for coding runs, one for the chat |
| Time for one attempt | 30 minutes |
| Silence before a sandbox counts as lost | 90 seconds |
| Events kept for one attempt | 2,000 |
| Memory of a sandbox | 4 GB |
| Processors, and processes, of a sandbox | 2, and 512 |

The tokens an attempt used count against the workspace's daily token budget.
The budget is checked when a run is queued and when it starts, not while it runs,
so a run can end over it.

## What is sent, and to whom

The coding agent reads the repository's files as it needs them, and what it
reads goes to the **model provider**, Anthropic for Claude and OpenAI for Codex, on the
key the workspace saved. So do the
task's title, notes and checklist, the agent's prompt, and anything it reads
through Flowline's tools, which cover the whole workspace. Flowline has no
model key of its own.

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
sessions; the ones under way go on. The coding agents Flowline knows are the rows of `ACP_AGENTS` in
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
| Flowline's tools | Reading, and three writes on its own task | Reading only: a write is refused |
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
