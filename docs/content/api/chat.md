# Chat

The chat every page's header opens: Claude in a sandbox, reading
the workspace through Flowline's own tools, one session kept open between
messages. How it runs is on [Coding runs](../concepts/coding-runs.md#the-chat).
Source: `services/agents/chat.jac`.
{ .fl-lede }

!!! info "What the chat needs"

    A server with a [sandbox host](../get-started/sandbox-host.md) and a
    workspace with an Anthropic key ([AI agents](ai-agents.md)): the chat stays on
    Claude whichever coding agent the roles run on. `WorkspaceView.chat_needs_key` says
    when that key is missing. The agents need not have been started. Its token on
    [`/mcp`](mcp.md#a-chats-token) offers the reading tools, and creating a task, moving one
    and setting its due date or pull request link.

No walker here waits on the model. A message is stored, the chat's sandbox
takes it on its next sync, and the page reads the answer with
`ListChatEvents`.

Every refusal is `{"ok": false, "error": <code>, "message": <text>}`, and every
walker that changes a chat answers `{"ok": true, "chat": ChatView}`.

| Code | When |
| --- | --- |
| `empty` | The message is blank |
| `too_long` | The message is over 4,000 characters |
| `no_sandbox` | The server has no sandbox host |
| `no_key` | The workspace has no Anthropic key |
| `key_refused` | Anthropic refused the saved key, and it has not been replaced |
| `no_tokens` | The workspace's daily token budget is used up |
| `no_repo` | "With the repository" on a project with no repository |
| `busy` | A message while the last one is still being answered |
| `not_found` | An id that is not one of the caller's chats |

::: walker StartChat h3

Starts a chat with its first message and queues it. `project_id` is the project
the page is on, which the agent is told; `with_repo` gives the chat a copy of
that project's repository. The chat's title is the message's first line. A
workspace keeps its 20 newest chats: starting one deletes an older one that is
not running, with its events.

**Reports** `{"ok": true, "chat": ChatView}` with the chat `queued`
([`ChatView`](types.md#chatview)).

::: walker SendChat h3

The next message of a chat. A chat whose sandbox stopped is queued again, and
its new session is first told the conversation so far.

**Refuses** `busy` while the last message is unanswered.

::: walker StopChat h3

Stops the answer in progress: the bridge sends the agent `session/cancel` and
the session stays. A message the sandbox has not taken yet is closed with
"Stopped." There is no way to end the session by hand; it ends after 10 quiet
minutes.

::: walker ListChatEvents h3

A chat and what its agent did after `after`, up to `page_size` events (100, at
most 500), as the [run events](agents.md#listrunevents) of a coding run. A
`turn` event ends each answer: its `ref` is the message's number and its
`status` the agent's stop reason (`end_turn`, `cancelled`, ...).

**Reports** one [`ChatPage`](types.md#chatpage). Never cached.

::: walker ListChats h3

The workspace's chats with a message, newest first.

**Reports** one list of [`ChatLine`](types.md#chatline).
