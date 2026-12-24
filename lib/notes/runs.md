# runs

A coding run in the browser: the words the task sheet and the AI page use for
it, and the events its agent sent, read a page at a time and turned into what
the panel draws. A review has no events and its words are in `AgentRunRow`.

## PlanEntry

One line of the agent's plan: `pending`, `in_progress` or `completed`.

## RunMoment

One line of the timeline: a `step`, a `message`, a `notice` (the bridge's own
line) or an `attempt`, which marks where a later try began. `row` is the event
it was made from, the first one for a message in several parts.

## runFacts

What `RunFacts` says of a coding run. The time, the steps, the tokens and the cost are
those of its current attempt, held to that attempt's limits (`AgentRun.limits`), so a run
that was tried again leads with which one it is. A run claimed before the limits has
zeros there and shows the facts it always did.

## workedSeconds

The time the agent worked: the waits for a person are left out, as its time limit leaves
them out, so the clock stands still while it asks. Read off the clock, not added up, so a
tab that was in the background shows the true time; never below zero.

## costFact

Claude's cost comes only when its prompt ends, so a running attempt says its limit alone.
An agent with no cost limit (Codex reports no cost) shows none.

## codingStatus

A run that was told to stop keeps the status `running` until its sandbox has
ended, so it says Stopping.

## asksFirst

Whether an agent asks a person before it acts, from its row in `ACP_AGENTS`. An agent the
registry no longer holds is taken to ask, so no line says less than is true.

## codingLine

The attempt is not given "of three": a person's Retry goes on counting. A done run
names its pull request: opened when it pushed the branch, worked on when it ran on the
task's own pull request.

## askWord

The push's ask names its two options in its own words; an agent's ask uses the
words Flowline gives each kind, whatever the agent called them.

## leadOf

A summary's first paragraph that is not a heading, for a closed card.

## sameWords

The server cuts and trims the parts of a message, so spaces do not count.

## eventsAfter

The rows after `after`: new ones, and old ones that changed. A run that is
gone or not the caller's answers an empty page.

## mergeEvents

A rewritten row comes again with a new `seq` and the same `first_seq`, so it
takes its old place.

## planOf

The plan of one attempt. Its body is the agent's own words in JSON: what does
not read as a list of text and status is no plan.

## timeline

A long message arrives in parts, as separate rows with one `ref`. Parts that
follow each other are joined as they are: the spaces are in them.
