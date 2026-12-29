# chat

The chat (#197): a person's conversation with the Claude Agent SDK, which runs in a
sandbox like a coding run and reads the workspace, creates tasks and moves them through Flowline's tools. No
request waits on the model: `SendChat` keeps the message, the bridge's next sync
takes it (runapi.jac), and the panel reads the events as they land. A chat is a
`ChatSession` under the `AgentRuns` box, beside the runs, and its events are
`RunEvent` rows under it.

## CHAT_RULES

What the agent is told before the first message of each sandbox. The chat's
token opens the reading tools and `CHAT_WRITES` (#277), and the bridge
refuses every ask, so the rules say so rather than leave the agent to find out. A
person's words are enough for a write. The rules are not what limits the
agent: `chat_refusal` in services/mcp/server is.

## ChatStarts

A sandbox's name to "asked", "up" or "down" (`starting`), as `Starts.starting`
is for coding runs.

## CHAT_STARTS

The one `ChatStarts` the tick and the start threads share, read inside
`with CHAT_STARTS as held`.

## chat_said

What the start of one chat sandbox came to, read under the guard.

## chat_problem

Why this workspace cannot chat now, as a refusal: no sandbox host, no
Anthropic key, or the day's tokens are spent.

## text_problem

An empty message, or one longer than `chat_chars`.

## add_ask

A message, numbered from 1. `after` is the chat's newest event at the time, so
the panel draws the message above what the agent does next. A chat with no
sandbox is queued for one.

## chat_repo

The repository a chat "with the repository" clones: the project's own
(`repo_of_project`), or the first by name when it has several and no main one.

## close_asks

End every message up to `upto` that the bridge will never answer, saying why on
the message itself. The server writes no event of its own: a bridge may still
hold events it numbered, and they would collide.

## chat_memory

The conversation so far, for a sandbox started after the last one stopped: the
agent of a new sandbox remembers nothing. The newest part is kept.

## chat_preface

The rules, the repository, the project the person is on and the conversation
so far. The bridge puts it before the first message it sends.

## claim_chat

The job, as for a coding run, with `chat` (`took`, `preface`, `idle_minutes`)
instead of a prompt, and a `repo` only for a chat with the repository. The
bridge checks a clone out on a branch of its own, so the chat names one, as a
coding run does: with none, `git checkout -b ""` failed every such chat. A chat
that cannot start ends its messages instead.

## start_chat

Mints a read token for the chat's repository on the start's thread, then starts the
sandbox. A chat clones once and runs no git after, so it never asks for a fresh one,
and a mint that fails leaves the clone without a token, which a public repository
does not need.

## end_chat

The sandbox is gone. A failure ends every waiting message with why; a quiet end
(idle, or making room) ends only the one the agent took, and a message it never
took queues the chat again.

## idle_seconds

How long a chat's sandbox waits for the next message: 10 minutes, or
`FLOWLINE_CHAT_IDLE_SECONDS`, which the gates set to a few seconds.

## chat_idle

Past the idle stop with nothing to answer. The bridge stops itself first;
this catches one that did not.

## watch_chat

What a tick does for a chat whose sandbox is up or starting: settle its end, a
start that failed, a lease that ran out, or an idle or old sandbox.

## tend_chats

One tick of a workspace's chats. One chat has a sandbox at a time
(`chat_sandboxes`): a chat that waits stops another that is not answering. A quiet
tick writes nothing. A chat's sandbox counts against the server's limit too
(`server_room` in coding), and a start marks the workspace served.

## forget_old_chats

Keeps the newest `chats` (20) a workspace has, with their events. A chat whose
sandbox is up stays until it stops.

## run_chats

Every 2 seconds, so a message waits for a sandbox no longer than that plus its start.

## StartChat

A new chat with its first message, from the project the person is on. With the
repository, the project must have one.

## ListChats

The chats that have a message, newest first, for History.

## find_chat

The lookup base of the chat walkers: an owned chat, or `not_found`.

## SendChat

The next message. One at a time: `busy` while the agent answers the last one.

## StopChat

Stops the answer in progress. The bridge cancels a message it took
(`session/cancel`); one it has not taken ends here.

## ListChatEvents

The chat and its events after `after`, a page at a time.
