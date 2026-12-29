"""The tools the MCP endpoint offers: each spawns an existing walker and shapes its
report for a model."""

import logging;

glob tool_log: logging.Logger = logging.getLogger("flowline.mcp"),
     NO_TASK: str = "No task with that id in this workspace.",
     NO_STEP: str = "No step with that id on this workspace's flow line. get_flow_line "
         "lists the steps.",
     UNAVAILABLE: str = "Flowline could not do that right now. Try again.",
     READ_ONLY: str = "This access token is read only. A workspace owner can make a "
         "read and write token under Workspace, MCP.",
     NOT_IN_A_RUN: list[str] = ["create_task", "move_task"],
     RUN_ONLY: list[str] = ["finish_step"],
     BY_PROJECT: list[str] = ["get_flow_line", "get_board", "list_tasks"],
     OWN_PROJECT: str = "This run may read only its own task's project, ",
     BOARD_LIMIT: int = 200,
     BOARD_MAX: int = 500,
     PAGE_SIZE: int = 50,
     PAGE_MAX: int = 100;

def described(spec: dict[str, any], about: str) -> dict[str, any];
def schema_of(props: dict[str, any], required: list[str]) -> dict[str, any];
def tool_list -> list[dict[str, any]];
def listed_tools(may_write: bool, run_task: str) -> list[dict[str, any]];
def find_tool(name: str) -> dict[str, any];
def value_problem(key: str, spec: dict[str, any], value: any) -> str;
def args_problem(schema: dict[str, any], args: dict[str, any]) -> str;
def failed(message: str) -> dict[str, any];
def done(data: dict[str, any]) -> dict[str, any];
def lean(row: dict[str, any]) -> dict[str, any];
def step_names(holder: Root) -> dict[str, str];
def first_step(holder: Root) -> str;
def task_line(row: TaskRow, names: dict[str, str]) -> dict[str, any];
def task_detail(view: TaskView, names: dict[str, str]) -> dict[str, any];
def step_line(s: StepView, names: dict[str, str]) -> dict[str, any];
def text_list(raw: any) -> list[str];
def tool_get_workspace(holder: Root, args: dict[str, any]) -> dict[str, any];
def tool_get_flow_line(holder: Root, args: dict[str, any]) -> dict[str, any];
def tool_get_board(holder: Root, args: dict[str, any]) -> dict[str, any];
def tool_list_tasks(holder: Root, args: dict[str, any]) -> dict[str, any];
def tool_get_task(holder: Root, args: dict[str, any]) -> dict[str, any];
def tool_create_task(holder: Root, args: dict[str, any]) -> dict[str, any];
def tool_update_task(holder: Root, args: dict[str, any]) -> dict[str, any];
def tool_move_task(holder: Root, args: dict[str, any]) -> dict[str, any];
def tool_add_checklist_item(holder: Root, args: dict[str, any]) -> dict[str, any];
def tool_set_checklist_item(holder: Root, args: dict[str, any]) -> dict[str, any];
def tool_finish_step(holder: Root, run_id: str, args: dict[str, any]) -> dict[str, any];
def run_tool(holder: Root, name: str, args: dict[str, any]) -> dict[str, any];
def run_project(holder: Root, run_task: str) -> str;
def run_reads(name: str, args: dict[str, any], scope: str) -> str;
def only_own(name: str, out: dict[str, any], scope: str) -> dict[str, any];
def call_tool(
    holder: Root,
    name: str,
    args: dict[str, any],
    may_write: bool,
    run_task: str,
    run_id: str = "",
) -> dict[str, any];
