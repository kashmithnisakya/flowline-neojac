# AI agents

Every role that owns a step of the flow line has one agent, made by Flowline.
It wakes when a task lands on one of its role's steps and runs on the
workspace's **own** Anthropic key. Sources: `services/agents/crew.jac`
(agents) and `services/agents/keys.jac` (the key).
{ .fl-lede }

!!! info "What runs today"

    `SeedWorkspace` makes the agents with the flow line, one for each role
    that owns a step, off, on the Claude Agent SDK and on Sonnet. A workspace
    set up before them gets them on its first `ListAgents`. None is created or
    deleted by hand ([#196](https://github.com/kashmithnisakya/flowline-neojac/issues/196)).

    On a server with a [sandbox host](../get-started/sandbox-host.md), an agent
    that is on queues a [coding run](../concepts/coding-runs.md) when a task
    lands on one of its steps. For now a run cannot change the repository: it
    plans, reads the code and says what it would change.

    An agent's canvas (`/agent?id=`) draws that setup as six fixed nodes in
    the order a run takes them: **When** (its role's steps), **Brief** (the
    prompt), **ACP agent** (the coding agent and model), **Allowed** (the
    repository and commands), **Ask** (every ask refused, for now) and
    **Result**. Brief, ACP agent and Allowed save through `SaveAgent`; the
    canvas itself keeps only where each node sits
    ([#198](https://github.com/kashmithnisakya/flowline-neojac/issues/198)).

    An agent made by hand before each role had its own (an **older agent**) is
    still listed, never queues, and cannot be changed or switched on. Review
    agents went in [#195](https://github.com/kashmithnisakya/flowline-neojac/issues/195).

!!! warning "Bring your own key"

    Agent runs never use a key of Flowline's own. A coding run takes the
    workspace's Anthropic key into its sandbox for that run only. A key is
    sealed with `FLOWLINE_SECRETS_KEY` before it is stored, is never reported
    (only its last four characters are), and never appears on a run. Tokens
    used count against the workspace's daily token budget.

Every refusal is `{"ok": false, "error": <code>, "message": <text>}`.

## Agents

::: walker ListAgents h3

Makes any role agent the workspace is missing first, then **reports** one list
of [`AgentView`](types.md#agentview): the role agents in the roles' order, then
the older agents, oldest first. `for_role` marks a role agent. Each view counts
the agent's runs: `today` (queued on or after `today`), `working` (running now)
and, from `monday` on, `week_runs`, `week_done`, `week_cancelled` and
`week_tokens`. Both dates default to the server's day and its week. Never cached.

::: walker SaveAgent h3

Edits a role agent. It writes `prompt` (the brief), `rules`, `model`, `repo_id`
and `commands`; the rest of the setup is the role's, and any other field sent is
ignored. `role_id`, `steps` and `duties` must be sent as they are. A save
switches the agent off if no key is saved for its model. Each field is written
as sent, so the edit sheet and the canvas read the agent again just before they
save and send their own changes over it: the page that saves second keeps an
edit the other made (`saveAgentEdits` in `lib/agents`).

**Reports** `{"ok": true, "agent": `[`AgentView`](types.md#agentview)`}`.
**Refuses** `not_found` (no `agent_id`, or an unknown or foreign agent: an agent
is never created here), `older` (an older agent), `fixed_by_role` (`role_id`,
`steps` or `duties` differ from the agent's), `too_long`, `bad_model` (not one of
Anthropic's models), or `bad_commands` (more than 20 allowed commands, or one
over 200 characters).

| Field | Holds |
| --- | --- |
| `repo_id` | The repository for a task that has none of its own and whose project has not exactly one. One that is not this workspace's is dropped. |
| `commands` | What it may run without asking, up to 20, each one line of at most 200 characters. Nothing uses them yet: a run's every ask is refused. |

::: walker SetAgentEnabled h3

Turning an agent on needs the Anthropic key, a model and a sandbox host.

**Reports** `{"ok": true, "agent": `[`AgentView`](types.md#agentview)`}`.
**Refuses** `older` (an older agent cannot be turned on), `no_model` (no key, or
no model), `no_sandbox` or `not_found`.

::: walker SaveAgentCanvas h3

Saves where the canvas's nodes sit, and nothing else. The server keeps a node
only for one of the six keys (`when`, `brief`, `agent`, `allowed`, `ask`,
`result`), once each, clamps its position to 0 to 4000, and drops every other
node, every node's settings and every connection: the arrows are drawn from the
order, never stored. A canvas saved before
[#198](https://github.com/kashmithnisakya/flowline-neojac/issues/198) loses its
graph on the next save, and the page draws the six nodes where they start until
then. Nothing here changes what the agent does.

**Reports** `{"ok": true, "agent": `[`AgentView`](types.md#agentview)`}`.
**Refuses** `not_found`.

## The key

::: walker ListAiKeys h3

**Reports** one [`AiKeys`](types.md#aikeys): each provider's status, the models
its connected providers offer, the default model (no longer used), the daily token budget and
the tokens used today. `secrets_ready` is false when the server has no
`FLOWLINE_SECRETS_KEY`, so no key can be saved. `sandbox_ready` says whether the
server can run an agent: the page lets one be turned on only then. Never a key.

::: walker SaveProviderKey h3

Saves or replaces a provider's key. Anthropic is the only provider since
[#195](https://github.com/kashmithnisakya/flowline-neojac/issues/195): a key
saved before for OpenAI or a custom address stays sealed and unused, and
`RemoveProviderKey` still forgets it.

**Reports** `{"ok": true}`. **Refuses** `unknown_provider`, `no_secrets`,
`bad_key`.

::: walker RemoveProviderKey h3

Forgets the key. Agents on that provider are switched off and a default model on
it is cleared.

**Reports** `{"ok": true}`.

::: walker TestProvider h3

Asks the provider for its model list with the saved key. It reports only
whether the provider answered, never the key or the provider's own error text.

**Reports** `{"ok": true}`. **Refuses** `no_key`, `unreadable`, `refused`,
`unexpected`, `unreachable`.

::: walker SaveAiLimits h3

The daily token budget, between 1,000 and 50,000,000, and a default model
(empty, or a model a connected provider offers), which nothing reads since
agents are made with their role.

**Reports** `{"ok": true}`. **Refuses** `bad_budget` or `bad_model`.
