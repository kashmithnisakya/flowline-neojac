# crew

Agent walkers: one agent for each role that owns a step, made by Flowline
(#196), never created or deleted by hand. An agent hangs under the Agents box,
so every jid-addressed write resolves the row and checks owned() first. Only a
role's agent (`for_role`) queues; one made by hand before is an older agent,
listed and never run.

## sandbox_ready

Does FLOWLINE_SANDBOX name a host we know? Without one, no agent can be turned on.

## runner_problem

Why this coding agent cannot be used here, or {}: it is not one of ACP_AGENTS, the
workspace has no key for its provider, or the model is another provider's.
The coding lane asks it before it starts a run.

## edit_problem

Why a role agent's edit cannot be saved, or {}: a brief or rules too long, a
model that is not Anthropic's, or commands_problem's answer.

## model_ready

Is this agent's model one a connected provider offers right now?

## role_agents

Makes the agent of each of these roles that owns one of these steps and has no
agent yet, and answers the ones it made. The seed hands it what it just made,
since a step written in this request may not be found by a query in it.

## ensure_role_agents

Every agent of the workspace, after making any role agent it lacks: a workspace
set up before #196 gets its agents on its first ListAgents.

## run_counts

Runs per agent jid: today's, this week's (and of those done, cancelled and the
tokens), and how many are running. One pushed query from the earlier of the two
days, and one for the running ones.

## listed

The agents as views, role agents in the roles' order, then older agents
oldest first, each with its counts.

## ListAgents.today

The caller's day and the Monday of its week, as dates. Empty, the server's.

## SaveAgent.agent_id

Edit a role's agent: its brief, rules, model, repository and commands. There
is no create. Role, steps and duty are the role's: sent changed, they are
refused; every other field sent is ignored.

## commands_problem

Why these commands cannot be saved, or {}: too many, or one that is too long.
Said out loud, since a command dropped in silence looks allowed.

## kept_commands

The commands worth keeping: one line each, once. One too long is dropped, not
cut, since the cut would be another command that runs without asking.

## kept_repo

The workspace's own Repo by jid, or "" for one it does not own.

## SetAgentEnabled.agent_id

Switch an agent on or off. On needs a role agent, the key and a model, and a
sandbox host, asked in that order so the page can ask for the key first.

## clean_canvas

The canvas keeps where its six nodes sit and nothing else (#198): the nodes
are the agent's own settings, which `SaveAgent` writes. A free graph saved
before then has none of the six keys, so it opens in the default layout.

## SaveAgentCanvas.agent_id

Save where an agent's canvas nodes sit. Only positions are kept, so nothing
here changes what the agent does or may do.
