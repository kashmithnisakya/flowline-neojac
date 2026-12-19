# ai

flowline - AI page (/ai): everything AI in one place. The state card with the
switch, above the tabs; then the workspace's runs, each role's responsibilities and
what is sent. It polls while a run is open. Stateful shell: data here, the parts
under components/ai.

The Runs tab has two arrangements. While AI is off and nothing has run (`quiet`),
"What is sent" has the main column, since it is what a person reads before turning
AI on, and the empty Activity sits in the side column. Otherwise Activity leads.
A filter never changes the arrangement: `hasRuns` follows the unfiltered list only.

## keptShape, keepShape

What this browser last drew (`AI_SHAPE_KEY`: on, off or quiet, the table's rows and
its height), so the first frame is the loaded one: the card's words, the
arrangement and the table's room. `ready` is the first load only; `loading` also
covers a change of filter, which must not fall back to the kept shape.

## tabFromAddress

The tab the address names (?tab=models), else the agents.

## AiPage

Refetch the pages on screen while a run is open, so a row settles itself.

## AiPage.fetchRuns

Every page on screen again, in one read, so a poll keeps what was paged in.
