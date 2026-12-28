# crew

Agent walkers: one agent for each role that owns a step, made by Flowline
(#196), never created or deleted by hand. An agent hangs under the Agents box,
so every jid-addressed write resolves the row and checks owned() first. Only a
role's agent (`for_role`) queues or is listed; one made by hand before is an
older agent, which stays stored and never runs.

## model_problem

Why this coding agent cannot run this model, or {}: it is not one of ACP_AGENTS, or the
model is another maker's or none of its own. "openai:" is Codex's default model: Flowline
names none, so Codex picks.

## runner_problem

`model_problem`, or no key for the agent's maker.
The coding lane asks it before it starts a run.

## main_runner

The coding agent most role agents have, for the bar and the first visit's card; a tie goes
to the first in ACP_AGENTS. Nothing stores it: it is what the roles say.

## edit_problem

Why a role agent's edit cannot be saved, or {}: a skill file over 8,000
characters, a model no provider offers (an agent is always on, so it always has one),
or commands_problem's answer. A file
that joined its old rules and ran over is no reason to refuse another change, so
the text the agent already has passes at any length, and the commands it already has
pass too: one stored joined before the rule would otherwise refuse every save.

## starting_skill

Flowline's own text for this agent (#222): its role's line, then a section for
each step it wakes on that `ROLE_SKILLS` knows. The step's name is written as the
workspace has it. A role or a set of steps Flowline has no text for gets the one
text every agent had before.

## skill_of

The agent's skill file, whole: what the page shows and what a run is told. An
empty `prompt`, or the text every agent started with before #222, stands for
Flowline's version, so a role on it follows when that text changes. `rules` was a
field of its own before #222: it is read onto the end until the next save, which
keeps both as one text.

## agent_view

`prompt` is `skill_of`, never the field, and `starting` is Flowline's version, so a
page can tell an edited file from an untouched one and offer the way back.

## role_agents

Makes the agent of each of these roles that owns one of these steps and has no
agent yet, and answers the ones it made. The seed hands it what it just made,
since a step written in this request may not be found by a query in it.

## ensure_role_agents

Every agent of the workspace, after making any role agent it lacks: a workspace
set up before #196 gets its agents on its first ListAgents.

## run_counts

Runs per agent jid: today's, this week's (and of those done, cancelled and the
tokens), and how many are running or waiting on a person. One pushed query from the
earlier of the two days, and one for each of those two states.

## listed

The role agents as views, in the roles' order, each with its counts. An older
agent is left out: nothing on the page can use one.

## ListAgents.today

The caller's day and the Monday of its week, as dates. Empty, the server's.

## SaveAgent.agent_id

Edit a role's agent: its skill file, coding agent, model, repository and commands. There
is no create. An empty `runner` keeps the one it has. Role, steps and duty are the role's: sent changed, they are
refused; every other field sent is ignored. `rules` still arrives from a page
loaded before #222, and joins the end of the file.

## SaveAgent.apply

Flowline's own text is kept as an empty `prompt`, so the role goes on following
it. A save that changes only the model leaves `prompt` and `rules` as they are.

## UseAgent.runner

Choose the coding agent, its model and, where it needs one, its key, for every role or
the one `agent_id` names, in one write: a half of it would leave a role with no key to run
on. It starts nothing (`StartAgents` does), and the skill files stay as they are.

## commands_problem

Why these commands cannot be saved, or {}: too many, or one that is too long.
Said out loud, since a command dropped in silence looks allowed.

## kept_commands

The commands worth keeping: one line each, once. One too long is dropped, not
cut, since the cut would be another command that runs without asking.

## kept_repo

The workspace's own Repo by jid, or "" for one it does not own.
