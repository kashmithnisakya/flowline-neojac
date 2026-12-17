# AgentRunRow

One AI review in the task sheet, as a card. A coding run has a card of its own
(`run/CodingRun`), which this draws in its place. Dashed while it is working or wants
an answer, an ordinary solid card once settled, with the review on GitHub and
Retry or Cancel when they apply.

## runStatus

The word beside the run's name, here and on the AI page. A coding run's words
are in `lib/runs`.

## runLine

The line under the title: findings once done, else what it is doing or why not.
