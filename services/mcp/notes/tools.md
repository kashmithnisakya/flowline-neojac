# tools

The tools the MCP endpoint offers an AI client, and what each does. A tool
spawns an existing walker on the token's workspace and shapes its report for
a model to read: names beside ids, empty fields left out. It has no rules of
its own, so what a tool may do is what the walker lets a signed-in caller do.

## tool_list

Every tool: its name, what it says of itself to the model, whether it writes,
and its input schema. The schema is the one source of what a tool takes: the
client is sent it, and args_problem checks a call against it.

## listed_tools

The tools as a client is listed them. A token that may not write is not
shown the tools that do, and a run is not shown NOT_IN_A_RUN.

## args_problem

Why these arguments do not fit a tool's schema, or "". An argument the schema
does not name is refused, not dropped: a model that misspells one should hear
of it.

## lean

A row without its empty fields. What a model reads is paid for by the word.

## first_step

The flow line's first step, where a task made with no step lands, as it does
from the board's own dialog. "" when the workspace has no flow line.

## task_line

A task as a list shows it. `step` is the step's name; `status` is what the
step's kind means (Done, Blocked), which is how a model tells a finished task.

## task_detail

A task in full: the list's line and its notes, checklist items with their
ids and the GitHub state. No people since #194.

## tool_create_task

The checks the walker makes silently are made here first, so the answer can
say which one failed: CreateTask reports nothing for a blank title, a project
that is not the caller's or a step whose rule refuses.

## tool_update_task

UpdateTask overwrites every field it is sent, so the task is read first and
every field goes back, the given ones changed. The step is never one of them:
a move is move_task's, which is where the rules and the hand-off are.

## tool_get_board

The rows grouped as the board groups them: a task with no step, or a step
that is gone, sits under the first step of its status's kind.

## NOT_IN_A_RUN

What a coding run may not use at all. A new task is not its own. A move could
queue another run, hand the task to someone or close its issue on GitHub.

## call_tool

A run (`run_task`) reads its task's project and writes to its own task only. The
id is compared as it was sent, so any other spelling of it is refused.

## run_project

The project a run's task is in now, read through `GetTask` on every call, so a task
moved to another project takes the run's reads with it. Empty once the task is gone.

## run_reads

Holds a run's read to its project before the tool runs: an empty `project_id` becomes
the run's (the default project may be another), any other is refused.

## only_own

Holds a run's read to its project after the tool runs: `get_task` of another project's
task is refused, and `get_workspace` lists the run's project alone.

One call. An unknown tool is the protocol's error, so it is marked `unknown`
for the endpoint; everything else a tool can say is a result. A tool that
reads is caught when it raises. A tool that writes is not: the call then
raises, and the runtime keeps nothing of what the walker had changed.
