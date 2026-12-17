# StepRunsOn

Only for an agent that works in a repository (`codes` in `lib/coding`): the
coding agent that does the work, the repository for a task that has none of
its own, and the commands it may run without asking.

The copy says what a run does today, which is to read. It changes with
`READ_ONLY` in `services/agents/coding`.

## StepRunsOn.commands

The text is split on its line ends and kept as typed, blank lines included, so
a new line can be started. The server drops the blank ones, and refuses too
many or one that is too long.
