# AI agents

An agent is an AI teammate that plays one of the workspace's roles. It wakes
when a task lands on the steps it names, uses only the tools its access allows,
and runs on the workspace's **own** Anthropic key. Sources:
`services/agents/crew.jac` (agents) and `services/agents/keys.jac` (keys).
{ .fl-lede }

!!! info "What runs today"

    Any agent can be saved, drawn on its canvas and switched on, but only a
    **coding agent** (it holds `read_repo` and `edit_repo`) runs: on a server
    with a [sandbox host](../get-started/sandbox-host.md), a task that lands
    on one of its steps (in one of its projects) queues a
    [coding run](../concepts/coding-runs.md), which needs a repository and no
    pull request. For now a coding run cannot change the repository. It plans,
    reads the code and says what it would change. An agent's canvas is its
    design: the run follows the agent's setup, not the drawn graph.

    An agent that works in a repository cannot be saved on a server with no
    sandbox host. Its tools (`read_repo`, `edit_repo`, `run_commands`,
    `open_pr`) and its `implement` duty are in the registries, the pages leave
    them out, and `SaveAgent` refuses them there.

    Review agents, and the tools only they used (`read_pr`, `comment_on_pr`,
    `search_tasks`, `suggest_fields`, `add_checklist`, `write_note`,
    `move_task`), were removed in
    [#195](https://github.com/kashmithnisakya/flowline-neojac/issues/195).
    One saved before is still listed, never queues, and its retired tools drop
    from its setup when it is opened; `SaveAgent` refuses them as `bad_tool`.

!!! warning "Bring your own key"

    Agent runs never use a key of Flowline's own. A coding run takes the
    workspace's Anthropic key into its sandbox for that run only. A key is
    sealed with `FLOWLINE_SECRETS_KEY` before it is stored, is never reported
    (only its last four characters are), and never appears on a run. Tokens
    used count against the workspace's daily token budget.

Every refusal is `{"ok": false, "error": <code>, "message": <text>}`.

## Agents

::: walker ListAgents h3

**Reports** one list of [`AgentView`](types.md#agentview), oldest first. A
workspace with no agents reads empty. Never cached.

::: walker SaveAgent h3

An empty `agent_id` creates an agent (up to 30 per workspace), otherwise it
updates the addressed one. It saves the setup only: whether the agent is on is
`SetAgentEnabled`, and its canvas is `SaveAgentCanvas`. `projects` empty means
every project; `steps` and `projects` keep each id that names one of this
workspace's own, once. A save switches the agent off if its model has no key.

**Reports** `{"ok": true, "agent": `[`AgentView`](types.md#agentview)`}`.
**Refuses** `bad_name`, `bad_role` (not one of this workspace's roles),
`bad_event`, `bad_mode`, `too_long`, `no_sandbox` (the setup works in a
repository and the server has no sandbox host), `bad_tool`, `no_access` (a tool
needs suggest or write access the agent lacks), `no_runner` (`runner` is not one
of `ACP_AGENTS`), `no_key` (no key for the runner's provider), `bad_commands` (more than
20 allowed commands, or one over 200 characters), `bad_model` (also a model that
is not the runner's provider's), `too_many`, or `not_found` for an unknown or foreign agent.

Three fields are kept only for an agent that works in a repository:

| Field | Holds |
| --- | --- |
| `runner` | The coding agent that does the work, a key of [`ACP_AGENTS`](types.md#coding-runs). It decides which provider's key and models the agent can use. |
| `repo_id` | The repository for a task that has none of its own and whose project has not exactly one. One that is not this workspace's is dropped. |
| `commands` | What it may run without asking, up to 20, each one line of at most 200 characters. Nothing uses them yet: a run's every ask is refused. |

!!! warning "Send the whole setup"

    A save writes every field it is sent, like `UpdateTask`, so omitting
    `tools` or `steps` clears them.

::: walker SetAgentEnabled h3

Turning an agent on needs a model whose provider has a key.

**Reports** `{"ok": true, "agent": `[`AgentView`](types.md#agentview)`}`.
**Refuses** `no_model` or `not_found`.

::: walker SaveAgentCanvas h3

Saves the flow drawn for the agent: nodes (`trigger`, `prompt`, `tool`,
`condition`, `approval`) and the connections between them. The server rebuilds
the canvas from what it understands: unknown node types, tools and keys are
dropped, positions are clamped, and a connection to a node that is gone is
dropped. It never widens what the agent may do.

**Reports** `{"ok": true, "agent": `[`AgentView`](types.md#agentview)`}`.
**Refuses** `not_found`.

::: walker DeleteAgent h3

Past runs stay, as history.

**Reports** `{"ok": true, "deleted": <id>}`. **Refuses** `not_found`.

## Models and keys

::: walker ListAiKeys h3

**Reports** one [`AiKeys`](types.md#aikeys): each provider's status, the models
its connected providers offer, the default model, the daily token budget and
the tokens used today. `secrets_ready` is false when the server has no
`FLOWLINE_SECRETS_KEY`, so no key can be saved. `sandbox_ready` says whether the
server can run a coding agent: the pages offer one only then. Never a key.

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

The default model for new agents (empty for none, or a model a connected
provider offers) and the daily token budget, between 1,000 and 50,000,000.

**Reports** `{"ok": true}`. **Refuses** `bad_budget` or `bad_model`.
