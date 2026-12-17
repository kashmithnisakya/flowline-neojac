# RunPanel

What a coding run did, under its card in the task sheet: who ran it and for
how long, the plan when the agent sent one, then its steps and messages in the
order they came.

## RunPanel

There is no timer here. `AgentRuns` already reads the runs every five seconds
while one is open, and a run carries the number of its newest event (`seq`),
so the panel asks for events only when that number moved or the run settled.

## RunPanel.catchUp

Reads until it holds what the run said it had. One read at a time: a newer
number arriving meanwhile is in `wanted`, which the loop looks at. An empty
page ends it. What was read is kept in a `Ref`, since state read after an
`await` is the value last shown.
