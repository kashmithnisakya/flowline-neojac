# ai

flowline - Agents page (/ai): whether the agents run as one bar at the top (`AiState`,
or `StartCard` until a person starts them), then a segmented control in the header
between the role agents and Activity, the workspace's runs. It polls while a run is open. Stateful shell: data
here, the parts under components/ai and components/agents.

From lg up the Agents view fills the window and its two sides scroll by themselves;
Activity is as long as its list. The Agents view stays mounted under Activity once
seen, so the picked role and an edit in hand are there on the way back.

`loadAll` reads the workspace beside its own data, as every page does, so the
sidebar's projects are drawn on Activity too (#291 item 3).

The key, the daily limit, "What is sent" and Ready for agents are the Settings view
(#291 item 14; Settings › AI until then): an old `?tab=key` or `?tab=models` opens it.
A key saved there calls `changed`, which reads the state, the agents and the workspace
again. `AGENT_KEY_EVENT` (from `openAgentKey`) opens the view on that maker's row with
its field open, which a remount of `AgentSettings` (`keyAsks`) makes happen twice in a
row. Pause all agents (`pauseAll`) shows once the agents are started.

## keptShape, keepShape

What this browser last drew (`AI_SHAPE_KEY`: the state, and `quiet` for a workspace with
no run and none expected), so the first frame is the loaded one. A day's limit is kept as
"on": it is gone by the next day. The main agent is kept with it, since the card's field
is named for its maker. `ready` is the first load only; `loading` also covers a
change of filter, which must not fall back to the kept shape.

## tabFromAddress

The view the address names (`?tab=activity`, or `runs`, its old name), else the agents.

## AiPage

Refetch the pages on screen while a run is open, so a row settles itself. The keys come
with them: a run is what finds out that the provider refuses the key.

## AiPage.checkKey

Asks the provider about a key just given, once the agents have started, so a wrong one
shows here and not on the first task. A provider that cannot be reached says nothing.

## AiPage.choose, AiPage.moveTo

One dialog for both: from the bar it is for every role (`chooseFor` is ""), from a role's
skill file for that one. `opens` gives each opening a form of its own, so a key typed and
left is not there the next time. A choice is one walker (`UseAgent`), and only a key just
given is asked about after.

## AiPage.fetchRuns

Every page on screen again, in one read, so a poll keeps what was paged in.
