# chat

The browser's half of the chat (#197). The walkers are in
`services/agents/chat`; a page opens the panel with `openChat`.

## CHAT_EVENT

`openChat` sends it with `{"prompt"}`: the layout opens the panel, and the panel
starts a new chat with the prompt in its composer when there is one.

## CHAT_KEY

The chat this browser had open, so the panel opens on it again. `forgetSession`
clears it with the other session keys.

## ChatTurn

One message and what the agent did about it, up to the next message. `end` says
why an answer stopped short; `over` is false while it is on its way.

## chatState

"new" before the first message, "starting" while a sandbox starts for the agent,
"answering" while it works, "ready" for the next message.

## endText

What a turn's stop reason says to a person. A full answer says nothing.

## chatTurns

The events between one message and the next belong to the first. Each turn's
events go through `timeline` alone, so one answer's words are never joined to the
next answer's when the agent numbers its messages the same way.

## replyOf

A walker's reply as a `ChatReply`. A refusal brings its own sentence; anything
else that fails says the chat is not available.

## chatAfter

The chat and a page of its events after `after`, or None when it is gone.

## changedTasks

Whether these new events hold a task the chat made or moved (#277). A step is named by
its tool, "mcp__flowline__move_task" from Claude.

## tellTasksChanged

The open page reads its tasks again, and the sidebar its counts.
