# ai

flowline - Agents page (/ai): what the agents run on as one bar at the top
(`AiState`), then a segmented control in the header between the role agents and
Activity, the workspace's runs. It polls while a run is open. Stateful shell: data
here, the parts under components/ai and components/agents.

From lg up the Agents view fills the window and its two sides scroll by themselves;
Activity is as long as its list. The Agents view stays mounted under Activity once
seen, so the picked role and an edit in hand are there on the way back.

The key, the daily limit and "What is sent" are in Settings › AI (R13): an old
`?tab=key` or `?tab=models` opens that section over the Agents view. A switch
flipped there sends `AI_CHANGED`, and the page reads its state again.

## keptShape, keepShape

What this browser last drew (`AI_SHAPE_KEY`: on, off or quiet, and whether the agents
could run), so the first frame is the loaded one: the bar's words. `ready` is the first load only; `loading` also
covers a change of filter, which must not fall back to the kept shape.

## tabFromAddress

The view the address names (`?tab=activity`, or `runs`, its old name), else the agents.

## AiPage

Refetch the pages on screen while a run is open, so a row settles itself.

## AiPage.fetchRuns

Every page on screen again, in one read, so a poll keeps what was paged in.
