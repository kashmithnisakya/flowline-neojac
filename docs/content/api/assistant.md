# Assistant

An LLM assistant that reads the workspace and never writes to it. The server
reads the facts first and passes them to one function the model answers
(`by llm()`): the deterministic [snapshot](insights.md#digest) for a question
or a standup, the board's own lists for a change. Source:
`services/assistant/assistant.jac`.
{ .fl-lede }

## How it stays grounded

- **One snapshot, no tools.** A question or a standup gets the
  [`Snapshot`](types.md#snapshot) for its date range (default: today) and
  nothing else. There is no tool use and no browsing.
- **The system prompt** for those is `ASSISTANT_RULES` in
  `services/assistant/assistant.jac`. It tells the model to answer only from
  the snapshot, never invent tasks, people, projects or dates, say plainly
  when the snapshot lacks the answer, and write about members in the third
  person.
- **A change is drafted from the board's lists, then checked.** An instruction
  to add or move a task runs under `CHANGE_RULES` instead, since a new task is
  by definition not in the snapshot. The model is given the steps, the
  projects, the people, the categories and a two-week calendar (for a move,
  the tasks with the step each is on) and fills in a draft. The server then
  looks every name up itself: a project, person, step, priority, category or
  date the board does not have is dropped, a task and a step are resolved to
  their ids, and the step's entry rules are checked. What it cannot propose it
  answers with a sentence of its own, never with the model's.
- **Up to three output retries** (`ANSWER_RETRIES`) for a reply that does not
  fit the declared result.
- **Model**: `jac.toml` names the `openai` model plugin and `gpt-4o-mini`
  (`[llm]` and `[llm.openai]`). The key is `OPENAI_API_KEY` in the server's
  environment; `JAC_LLM_MODEL` names another model and `JAC_LLM_ADDRESS`
  another OpenAI-compatible address
  ([Configuration](../get-started/configuration.md#features)).

!!! note "Failures report nothing"

    When the LLM call fails, the walker logs the cause on the
    `flowline.assistant` logger with a hint (check `OPENAI_API_KEY`,
    `JAC_LLM_MODEL` and the account's credit) and reports nothing. Ask shows
    "The assistant is not available right now. Try again in a moment."

::: walker AskOrPropose

What Ask's one input calls. One model call says whether the message asks for
a new task, a move or neither; a second drafts the task, drafts the move or
answers the question. Like `ProposeAction` it writes nothing.

`project_id` is the project the page is on: a new task with no project named
is proposed there. `to_date` is the caller's today, the day the draft's
calendar starts on, so "Friday" is the next Friday from it.

**Reports** one [`AssistantReply`](types.md#assistantreply): `kind` is `answer`
with `text`, or `change` with `proposal`. A blank `message` reports nothing.

| The message | The reply |
| --- | --- |
| A question | `answer`: the model's answer from the snapshot |
| Add a task | `change`: a `create_task` proposal with `project`, `assignee`, `step`, `step_id`, `status` and `due_date` as the board has them |
| Move a task | `change`: a `move_task` proposal with the task's `title` and `task_id` and the step's `step`, `step_id` and `status` |
| A new task with no title, or no project in the workspace | `answer`: a sentence saying what is missing |
| A move whose task is not on the board, or matches several | `answer`: a sentence naming what was asked, or the tasks that match |
| A move with no step the flow line has, or to the step the task is on | `answer`: a sentence listing the steps, or saying it is already there |
| A step whose entry rule refuses the task | `answer`: the rule, such as "Ready needs a due date" |

::: walker AskAssistant

**Reports** one string: the answer, usually two or three sentences. A blank
`question` reports nothing and makes no LLM call.

```bash
curl -X POST $API/services.assistant.assistant/AskAssistant -H "Authorization: Bearer $TOKEN" \
  -H "Content-Type: application/json" \
  -d '{"fields": {"question": "What is blocked and why?", "from_date": "2026-09-08"}}'
```

```json title="reports"
["Two tasks are blocked. Priya Raman's \"Write the migration plan\" waits on the schema review, and ..."]
```

::: walker WriteStandup

**Reports** one [`StandupNote`](types.md#standupnote) with a headline and four
lists: `shipped`, `in_flight`, `blocked` and `needs_attention`, each line naming
the person. `period` is free text for the model ("today", "this week"); the
snapshot window comes from `from_date` and `to_date`.

::: walker ProposeAction

Turns an instruction such as *"add a task for Nadia on the docs site"* into
**one proposed change**, by the same two calls and the same checks as
`AskOrPropose`. It writes nothing.

**Reports** one [`ProposedAction`](types.md#proposedaction). A blank
`instruction` reports nothing.

| `kind` | The client, after the user confirms |
| --- | --- |
| `create_task` | Resolves `project` and `assignee` by name, then calls [`CreateTask`](tasks.md#createtask) with the proposal's `step_id` |
| `move_task` | Calls [`MoveTask`](tasks.md#movetask) with the proposal's `task_id` and `step_id` |
| `none` | Shows the server's `note`: the message asked for no change, or for one that cannot be proposed |

Every name in a proposal is one the server found on the board, spelled as the
board spells it, and `step_id` and `task_id` are its own lookups. `MoveTask`
and `CreateTask` still check the step's entry rules when the change is
applied, since the board can change between the proposal and the confirmation.
