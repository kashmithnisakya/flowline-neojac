# crew

Agent walkers: an AI teammate that plays one role. An agent hangs under the
Agents box, so every jid-addressed write resolves the row and checks owned()
first. Setup (when, tools, access, prompt, model) and the drawn canvas are
saved here. Two kinds run: a review agent (read_pr and comment_on_pr) in runner.jac,
and one that writes code (read_repo and edit_repo) in coding.jac.

## setup_problem

Why this setup cannot be saved, as a refusal, or {} when it can. `f` holds
the walker's fields: name, role_id, event, tools, access, mode, prompt, rules,
model, duties, runner and commands. A setup that needs a sandbox is refused first for the
server having none, then for access, then for its runner and its commands.

## sandbox_ready

Does FLOWLINE_SANDBOX name a host we know? Without one, no coding agent can be
saved.

## needs_sandbox

Does this setup work in a repository's checkout: the Implement responsibility,
or any of the four repository tools?

## runner_problem

Why this coding agent cannot be used here, or {}: it is not one of ACP_AGENTS, the
workspace has no key for its provider, or the model is another provider's.

## model_ready

Is this agent's model one a connected provider offers right now?

## oldest_first

Oldest first; the jid breaks a tie so the order never changes between reads.

## ListAgents.reports

Every agent of the workspace, oldest first.

## SaveAgent.agent_id

Create or update an agent. An empty agent_id creates one. Setup only:
whether it is on is SetAgentEnabled's, and the canvas is SaveAgentCanvas's.

## SaveAgent.runner

The coding agent, the commands it may run without asking and its repository.
Stored for an agent that works in a repository, and emptied on any other.

## commands_problem

Why these commands cannot be saved, or {}: too many, or one that is too long.
Said out loud, since a command dropped in silence looks allowed.

## kept_commands

The commands worth keeping: one line each, once. One too long is dropped, not
cut, since the cut would be another command that runs without asking.

## kept_repo

The workspace's own Repo by jid, or "" for one it does not own.

## SetAgentEnabled.agent_id

Switch an agent on or off. On needs a model whose provider has a key.

## SaveAgentCanvas.agent_id

Save the flow drawn for an agent. The canvas is its design; the runner
follows the agent's setup, not this graph, so nothing here widens access.

## DeleteAgent.agent_id

Delete an agent. Its past runs stay, as history.
