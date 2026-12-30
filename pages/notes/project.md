# project

A project's fourth tab (#291 item 13): Board, Flow line, Roadmap, Settings. A project is
picked in this browser, so `/project?id=<jid>` picks the one it names and drops the id,
which is how Settings › Projects' rows and Ready for agents link here.

It reads the workspace beside the keys and the main coding agent, which Ready for agents
needs. Every write here drops the cached workspace and reads it again (`changed`).
