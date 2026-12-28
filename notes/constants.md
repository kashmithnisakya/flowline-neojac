# constants

flowline - shared vocabulary lists.

## STATUSES

Open work that someone has actually picked up, as opposed to Backlog
(not started) or Blocked (stopped). The Overview reads it as "active".

Statuses where "the PR merged" means the work is done: the board chip
suggests Done here, and auto-done repos move the card here on sync.

What a step MEANS independent of its name; the app keys behaviour on
the kind, so renaming a step is always safe.

Default colour key per kind; the client maps keys to literal classes.

What a transition carries: an issue (no code yet) or a PR (code,
waiting on a person). Empty is fine and means untagged.

What moves a task along a transition on its own, from the step the
arrow leaves: a GitHub label added to the issue or its PR (the
transition's `match` names it), the PR merging, a review asking for
changes. Empty means only a person moves it.

The board's filters as the account and a saved set store them: each
key with the value that means "no filter". A stored dict keeps only
the keys set to something else; the title search is never stored.
The project is the scope every page shares (lib/project), not a filter.

Each page a saved filter set can belong to, with its keys.

The flow lines Flowline seeds; there is one since #192 (Simple went with
the editor). The key persists on the flow line (WorkflowSteps.template_key),
so rename a template, never re-key it.
Roles, link_labels and link_carries are optional per template.

A review wanting changes takes this arrow, a person's or AI's.

The four roles. SeedWorkspace seeds these as Role nodes
(editable org data from then on); colors match the step each
role owns so the Roles tab echoes the canvas.

Unassigned and Validated are both `start`: validated but
unpicked work is still Backlog. Ready needs a due date and In
review a linked PR, whether a label or a person moves it.

Index-aligned with `links`, as are the carries, triggers and verdicts.
`link_added` marks an arrow added after workspaces were seeded (Final check's
way back to In review, #276): `ensure_verdicts` adds it, once, to a workspace
seeded before it.

What moves a task along the arrow without a person (see
TRANSITION_TRIGGERS). `link_github_labels` is each arrow's GitHub
label: what a label trigger waits for, and what crossing the
arrow writes for a repo with label sync; only `validated` stays.

Caps on what one workspace's AI may do: runs per day, and tries at one run.

`waiting` is a run that asked a person something (#229): the run API's sync sets it,
and the next sync without the ask clears it.

What an agent may be given. A tool's kind is the access it needs: read
always, suggest and write only when the agent's access allows them. A row
(a tool or a duty) whose `needs` is "sandbox" works in a checkout
of a repository: it is refused while the server has no sandbox host. A role's
agent takes its tools from its duty, so no page offers them.

Duty templates an agent starts from. `kind` names the flow line step kind it
usually wakes on; the page resolves it to this workspace's steps. Only an agent
that writes code (read_repo plus edit_repo) runs: the review duties and tools went
with the review runner (#195).

The coding agents a sandbox can start, each over the Agent Client Protocol:
the command, the provider whose key it runs on and how it gets that key: over the protocol
with the method `sign_in`, or for a row with `base_env` never at all: the agent reads a
stand-in from `key_env` and calls the bridge's door at the address in `base_env`, which puts
the key on as `key_header` (S11). A row is added once
the agent has run with no person and no
terminal, and the picker lists the rows, so it offers only what runs. --hide-claude-auth
keeps Claude on that key, never on a Claude login.
`model_env` names the variable it reads its model from, `model_value` what goes in it, and
`ask_mode` the mode it is held to. Codex's is the one without a sandbox of its own: that
one needs namespaces our container does not give (tried on 2026-12-21), so the container
and a checkout it can't write are what hold it. Its other settings are in the image
(`/etc/codex/config.toml` in `bridge/Dockerfile`). `asks` says the same for a person: every
sentence that differs by agent (#234) reads it, never the agent's key or its mode.

`session_meta` goes out when its session opens. Claude's turns off the settings file
a repository can carry, which could allow every command, run hooks of its own, start
MCP servers and pick the model, all without an ask (tried on 2026-12-16). The agent
then does not load a CLAUDE.md either, so a run's prompt tells it to read one.
`allowedTools` lets it use Flowline's own tools without an ask, which the bridge
would refuse; "flowline" is the name `bridge/run` gives that server. What those tools
may do is up to the run's token (services/mcp/server).

What a run is called, by its kind, as the log line says it.

Caps on one coding run: sandboxes at once a workspace, minutes of work,
minutes an ask waits for a person, seconds without a sync before the sandbox
counts as gone, events kept, bytes of one diff, rounds with a review, minutes
a merge waits for a pull request's checks, and the memory, processors and
processes of its container.

Bounds on what an agent may hold: the characters of its skill file, how many
commands it may run, and the length of one.

Where an agent's model comes from: the workspace's own account with the agent's maker.
`base` is also what a sandbox may reach (`way_out`), and `headers` how `TestProvider` signs
its question. The model "" is the agent's own default: no name is sent. `old_keys` says
that a key saved before #195 still counts. OpenAI's do not: they were given for reviews,
so a person is asked again (`AiProvider.for_agents`).

Kind -> legacy status. A move writes both, so insights, GitHub sync
and the assistant never have to learn what a step is.

Legacy status -> kind, for placing tasks that carry no step_id.

## BAD_PR

What a PR field says under text that is not a pull request link.

## SETUP_TEMPLATE

The one flow line setup gives every new workspace, with its roles. Setup offers
no choice: every workspace works the same seven steps.

## is_pr_link

A pull request link as the app reads one: http(s), with `/pull/<number>`
(GitHub and GitHub Enterprise). The "Needs a pull request" rule and the
PR fields on both sides use it, so text cannot pass for a PR.
