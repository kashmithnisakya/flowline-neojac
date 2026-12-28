# AI agents

Every role that owns a step of the flow line has one agent, made by Flowline.
It wakes when a task lands on one of its role's steps, does what its **skill
file** says and runs on **Claude** or **Codex**, on the workspace's **own** key.
No agent has a switch: a key starts them, and taking it away stops them. Sources: `services/agents/crew.jac`
(agents) and `services/agents/keys.jac` (the keys).
{ .fl-lede }

!!! info "What runs today"

    `SeedWorkspace` makes the agents with the flow line, one for each role
    that owns a step, on Claude and on Sonnet. A workspace
    set up before them gets them on its first `ListAgents`. None is created or
    deleted by hand ([#196](https://github.com/kashmithnisakya/flowline-neojac/issues/196)).

    On a server with a [sandbox host](../get-started/sandbox-host.md), once a
    person has [started them](#startagents), an agent queues a
    [coding run](../concepts/coding-runs.md) when a task lands on one of its steps. A run on Building
    changes files in its copy of the repository and runs commands, and once a person has seen the
    whole change Flowline pushes a branch and opens a pull request. A run on any other step reads
    the code, cannot change it, and says what it would change.

    An agent made by hand before each role had its own (an **older agent**) is
    kept but no longer listed. It never queues, and cannot be changed. The
    canvas, the edit sheet and the switches went in
    [#222](https://github.com/kashmithnisakya/flowline-neojac/issues/222), review agents in [#195](https://github.com/kashmithnisakya/flowline-neojac/issues/195).

!!! warning "Bring your own key"

    Agent runs never use a key of Flowline's own. A coding run takes the
    workspace's key for its coding agent into its sandbox for that run only. A key is
    sealed with `FLOWLINE_SECRETS_KEY` before it is stored, is never reported
    (only its last four characters are), and never appears on a run. Tokens
    used count against the workspace's daily token budget.

Every refusal is `{"ok": false, "error": <code>, "message": <text>}`.

## Claude or Codex

A **coding agent** is the program that does an agent's work in the sandbox. The
Agents page offers the ones Flowline runs, and no other:

| | Claude | Codex |
| --- | --- | --- |
| Made by | Anthropic | OpenAI |
| Runs on | The workspace's Anthropic key | The workspace's OpenAI key |
| Models | Haiku 5.5, Sonnet 5.5 (what a role starts on), Opus 5.5 | Its default model, GPT-6 Luna, GPT-6.2 Sol, GPT-6.3 Astra |
| What a run may do | Reads files. It asks before it edits or runs a command, and is refused | Reads files and runs any command, in a sandbox where it can write nothing in the checkout ([what the agent may do](../concepts/coding-runs.md#what-the-agent-may-do)) |

- **One choice is for all roles.** **Change agent** on the page's bar moves every role
  at once, with its model and, where one is needed, its key.
- **A role may have its own.** **Use another agent for this role**, beside its skill
  file, moves that role alone. Its row then says what it runs on. The bar speaks for
  the agent most roles have.
- **A skill file stays as it is** when a role changes agent.
- **The chat stays on Claude**, so a workspace on Codex alone has to add an Anthropic key
  to use it. The page and the chat both say so.

## When agents run

| The workspace | Its agents |
| --- | --- |
| Has no key | Do nothing, and a move says nothing about them |
| Has a key, saved while AI was off before #222 or with `SaveProviderKey` alone | Still do nothing, until a person presses **Start agents** |
| Has a key and was started | All run, whenever a task lands on one of their steps |
| Has roles on two agents and a key for one | The roles with a key run. A task that lands on another's step gets no run, and its log line says which key is missing |
| Removes a key | The roles that ran on it stop. A run that is working is cancelled, and one that waits is skipped |
| Has no key left that a role runs on | Have stopped, and wait for **Start agents** again |

The page's bar says which it is, and when they were started but nothing can run,
the one reason: the key was refused, or the day's runs or tokens are used. A task
that lands meanwhile gets no run, and none is made up for it later.

## The skill file

An agent's skill file is one Markdown text of up to 8,000 characters: what the
agent is told to do. The Agents page shows it beside the roles, where a person
edits it, replaces it with a `.md` file, downloads it, or goes back to Flowline's
version.

| | Flowline's version | The workspace's own |
| --- | --- | --- |
| Is | A text for the role, with a section for each step it owns (`ROLE_SKILLS` in `constants.jac`) | Whatever a save wrote |
| `AgentView` says | `prompt` equals `starting` | `prompt` differs from `starting` |
| When Flowline changes its text | The role follows | Nothing changes |

- **A step names its section.** A role with two steps has one for each, and a run
  is told which step its task landed on.
- **An agent from before skill files** keeps its words. One still on the prompt
  every agent shared moved to its role's own text; one that was edited is as it
  was. Its separate `rules` read as the end of the file, and the next save keeps
  the two as one. A file that ran over the limit this way is used whole, and has
  to be shortened only when its text is next changed.
- **It cannot widen what an agent may do.** Flowline always adds the task, its step
  and the rule for the run (read only, or on Building change files but not `.git`), and
  the bridge decides the rest
  ([Security](../concepts/security.md#a-skill-file-is-words-not-permission)).
  The page's footer under the file says which rule each role's runs get.

## Allowed commands

Under the skill file of a role whose runs may change files (Building's, and Final
check's for its [cleanup](../concepts/coding-runs.md#final-checks-cleanup)), the
Agents page lists the commands those runs may run without asking, such as the tests,
with **Edit commands**. A role whose runs only read has no list.

| | Claude | Codex |
| --- | --- | --- |
| A command on the list | Runs without asking, on the steps the list names | Runs |
| Any other command | Waits for a person's yes, and is refused on a project that [runs on its own](../concepts/coding-runs.md#a-project-that-runs-on-its-own) | Runs: Codex asks for nothing |

- **One a line.** A line allows that command, or it with more words after it:
  `python -m pytest` allows `python -m pytest tests/unit`.
- **Never joined.** A line that holds `;`, `&`, `|`, `$`, a backtick, `<`, `>`, `(`
  or `)` is refused when it is saved (`bad_commands`), since such a command never
  matches. The page says so before it sends anything. A list is checked only when it
  changes, so one stored with such a line before keeps saving with the skill file.
- **Up to 20**, each at most 200 characters. Blank lines and repeats are dropped.
- **Saved alone.** The save sends the commands over the agent as it reads now, so an
  edit of the skill file in another page is kept.

## Agents

::: walker ListAgents h3

Makes any role agent the workspace is missing first, then **reports** one list
of [`AgentView`](types.md#agentview), in the roles' order. An older agent is left
out. `prompt` is the skill file and `starting` is Flowline's version of it. Each
view counts the agent's runs: `today` (queued on or after `today`), `working` (running now)
and, from `monday` on, `week_runs`, `week_done`, `week_cancelled` and
`week_tokens`. Both dates default to the server's day and its week. Never cached.

::: walker SaveAgent h3

Edits a role agent. It writes `prompt` (the skill file), `runner`, `model`, `repo_id`
and `commands`; the rest of the setup is the role's, and any other field sent is
ignored. `role_id`, `steps` and `duties` must be sent as they are. Each field is written
as sent, so the page reads the agent again just before it saves and sends its
own change over it: a page that saves second keeps an edit another made
(`saveAgentEdits` in `lib/agents`). An empty `prompt`, or one equal to `starting`,
puts the role back on Flowline's version. `rules` joins the end of `prompt`.

**Reports** `{"ok": true, "agent": `[`AgentView`](types.md#agentview)`}`.
**Refuses** `not_found` (no `agent_id`, or an unknown or foreign agent: an agent
is never created here), `older` (an older agent), `fixed_by_role` (`role_id`,
`steps` or `duties` differ from the agent's), `too_long` (a changed skill file
over 8,000 characters), `no_runner` (not one of the coding agents), `bad_model`
(empty, or not a model of that agent's), `no_key` (another agent than before, with no key
saved for it), or `bad_commands` (more than 20 allowed commands, one
over 200 characters, or one joined to another: `;`, `&`, `|`, `$`, a backtick, `<`,
`>`, `(` or `)`).

| Field | Holds |
| --- | --- |
| `runner` | The coding agent, `claude` or `codex` (`ACP_AGENTS` in `constants.jac`). Left out, it stays as it is. |
| `model` | `provider:name`, such as `anthropic:claude-sonnet-5-5`. `openai:` with no name is Codex's own default model. |
| `repo_id` | The repository for a task that has none of its own and whose project names none. No page sets it since a project has a [main repository](projects.md#setmainrepo); one saved before keeps working. One that is not this workspace's is dropped. |
| `commands` | What it may run without a person on Building, and on Final check's cleanup on a project that [runs on its own](../concepts/coding-runs.md#a-project-that-runs-on-its-own), where nobody answers any other, up to 20, each one line of at most 200 characters with none of the marks that join commands. A command matches one whole or by its first words, never when it chains another. Codex asks nothing, so they do not limit it. The Agents page sets them ([Allowed commands](#allowed-commands)). |

::: walker UseAgent h3

What **Change agent** and **Use another agent for this role** call: the coding agent, its
model and, when one is sent, its key, in one write. `agent_id` names one role's agent;
left out, every role moves. An empty `model` is the agent's own first one (Sonnet, or
Codex's default). It does all of it or nothing, it starts nothing, and the skill files
stay as they are.

**Reports** `{"ok": true, "roles": <how many moved>}`. **Refuses** `no_runner`,
`bad_model`, `not_found` (an unknown, foreign or older agent), `no_key` (none sent and
none saved), `no_secrets` or `bad_key`.

## Start and stop

::: walker StartAgents h3

What **Start agents** calls. `runner` is the coding agent to start on; left out, the one
most roles have. It keeps `api_key` when one is sent, uses the key that
is saved when none is, and records that a person started the agents. An agent other than
the one most roles have takes every role, on its first model. It does all of
it or nothing: a refusal keeps no key.

**Reports** `{"ok": true, "enabled": true, "enabled_at"}`. **Refuses**
`no_runner`, `no_secrets`, `no_key` (none sent and none saved), `bad_key`,
or `no_sandbox` (the server has no sandbox host).

To stop them, remove the key ([`RemoveProviderKey`](#removeproviderkey)).

## The keys

::: walker ListAiKeys h3

**Reports** one [`AiKeys`](types.md#aikeys): each provider's status, the models
its connected providers offer, the default model (no longer used), the daily token budget and
the tokens used today. `secrets_ready` is false when the server has no
`FLOWLINE_SECRETS_KEY`, so no key can be saved. `sandbox_ready` says whether the
server can run an agent: agents start only then. A provider's `refused_at` is when
it turned the saved key away, and is empty while the key works; `roles` is how many
roles run on it. Never a key.

::: walker SaveProviderKey h3

Saves or replaces a provider's key, and clears `refused_at`. It starts nothing on
its own. The providers are `anthropic` and `openai`. A key saved for OpenAI or a custom
address before [#195](https://github.com/kashmithnisakya/flowline-neojac/issues/195) was
given for reviews of pull requests: it stays sealed and unused, OpenAI's is asked for
again, and `RemoveProviderKey` still forgets it.

**Reports** `{"ok": true}`. **Refuses** `unknown_provider`, `no_secrets`,
`no_key`, `bad_key`.

::: walker RemoveProviderKey h3

Forgets the key and clears a default model on it. The roles that ran on it
stop: a run that is working is cancelled and one that waits is skipped. When no role has
a key left the agents have stopped, and run again only after
[`StartAgents`](#startagents).

**Reports** `{"ok": true}`.

::: walker TestProvider h3

Asks the provider for its model list with the saved key. It reports only
whether the provider answered, never the key or the provider's own error text.
An answer clears `refused_at`, and a `401` sets it. So does a run or a chat whose
coding agent could not sign in.

**Reports** `{"ok": true}`. **Refuses** `no_key`, `unreadable`, `refused`,
`unexpected`, `unreachable`.

::: walker SaveAiLimits h3

The daily token budget, between 1,000 and 50,000,000, and a default model
(empty, or a model a connected provider offers), which nothing reads since
agents are made with their role.

**Reports** `{"ok": true}`. **Refuses** `bad_budget` or `bad_model`.
