# assistant

The assistant: byLLM over facts the server reads first. Hard-won constraints:
NO tools/ReAct or streaming (graph-reading tools and nested `root spawn` come
back empty), NO `:pub` (bare walkers require a JWT), and the model NEVER
writes: it fills in a draft, the server checks every name in it against the
board, and the UI applies the proposal through the ordinary walkers.

A message takes two model calls: `read_intent` says whether it asks for a new
task, a move or neither, then one of `draft_task`, `draft_move` or
`answer_question` runs. A change never falls back to `answer_question`: that
function is told to say when the snapshot lacks an answer, and a task that
does not exist yet is never in the snapshot (issue #29). A change the server
cannot propose is answered with a sentence of the server's own.

`sem` is the prompt the model actually sees, so every LLM-visible thing gets
one. The types the model fills hold only strings and booleans: the plugin
asks OpenAI for a strict JSON schema, and nothing here has checked an enum
through it. The walkers are bare (JWT-required) by design, and
`build_snapshot` is a plain def, never a spawn.

## ASSISTANT_RULES

Said to the model before `answer_question` and `write_standup`: who it is,
that it answers from the snapshot alone, and that people are written about in
the third person. `ANSWER_RETRIES` is how many times a reply that does not fit
its type is sent back to be corrected. Which model answers is not said here:
`jac.toml` names the `openai` plugin and its model, `JAC_LLM_MODEL` names
another where the server runs, and the key is `OPENAI_API_KEY`.

## CHANGE_RULES

Said before `read_intent` and the two drafts instead of `ASSISTANT_RULES`. A
draft describes something that is not on the board yet, so "answer only from
the snapshot, never invent tasks" is the wrong rule for it: the reply issue
#29 reports is what following that rule looks like.

## AssistantReply

What the one composer gets back: an answer, or a change to confirm.

## ProposedAction

What the server reports, never what the model returns. `step_id` and
`task_id` are the server's own lookups, so Apply names a step and a task by
id and a title is only what the card shows.

## BoardFacts

What a draft is given in place of the Overview snapshot: the steps, the
active projects with the page's own first, and for a new task the people, the
categories in use and `CALENDAR_DAYS` days with their weekdays, which is how
"Friday" becomes a date. A move gets the tasks instead (`BOARD_TASKS_MAX` of
the working set, Done from the last `BOARD_DONE_DAYS` days), each with the
step it is on.

## _llm_failed

The model call is the one part of the assistant outside the app's control
(key, credits, network). Log the cause for the operator here; the client only
ever gets an empty report, so nothing about keys or billing reaches a browser.

## same_name

The one name a list holds for what the model wrote, or nothing: the same
text whatever its case, else the only entry holding it as a whole word ("Sam"
for "Sam Ortiz", "review" for "In review"). Two entries that fit give
nothing, so a guess never reaches the board.

## task_proposal

A new task from a draft. Its project is the one named, else the page's, else
the default; its step the one named, else the first start step. A person,
priority, category or date that is not the board's is left empty. A step's
entry rule is checked here, so a task CreateTask would refuse is never
proposed.

## move_proposal

A move from a draft. The task is the one working task with that title, else
the only one holding the text; none or several is said in a sentence. The
step's entry rule is checked with the task's own due date and PR link, and
MoveTask checks it again at Apply.

## AskOrPropose.message

The composer's one entry point: decides whether the message is a question
or a board change, then answers or proposes. Like ProposeAction it only
suggests: the client applies a proposal through the ordinary walkers.

## AskOrPropose.project_id

The project the page is on, so a new task with no project named lands there.
It only orders the caller's own projects: an id that is not one of them
changes nothing.

## AskOrPropose.to_date

The browser's today, which is also the day a draft's calendar starts on.

## ProposeAction.instruction

Returns a suggestion only. The client confirms it and then calls the
ordinary CreateTask / MoveTask walkers, so the model never mutates. A
message that asks for no change, or a change that cannot be proposed, is
reported as kind `none` with the sentence in `note`.

NOTE: not `request`, the serve layer reserves that name for the HTTP
request object and the body field never reaches the walker.
