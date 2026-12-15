"""The assistant behind Ask: answers, standups and proposed changes from a fixed snapshot. The model never writes."""

import logging;
import datetime;

obj StandupNote {
    has headline: str,
        shipped: list[str],
        in_flight: list[str],
        blocked: list[str],
        needs_attention: list[str];
}

obj ProposedAction {
    has kind: str,
        title: str,
        project: str,
        assignee: str,
        status: str,
        priority: str,
        category: str,
        due_date: str,
        note: str,
        confidence: str,
        step: str = "",
        step_id: str = "",
        task_id: str = "";
}

obj AssistantReply {
    has kind: str,
        text: str = "",
        proposal: ProposedAction | None = None;
}

obj AskIntent {
    has add_task: bool,
        move_task: bool;
}

obj TaskDraft {
    has title: str,
        project: str,
        assignee: str,
        step: str,
        priority: str,
        category: str,
        due_date: str,
        note: str,
        confidence: str;
}

obj MoveDraft {
    has task: str,
        step: str,
        note: str,
        confidence: str;
}

obj DayName {
    has date: str,
        weekday: str;
}

obj BoardTask {
    has title: str,
        step: str,
        project: str;
}

obj BoardFacts {
    has today: str,
        days: list[DayName],
        steps: list[str],
        projects: list[str],
        people: list[str],
        categories: list[str],
        tasks: list[BoardTask];
}

glob ASSISTANT_RULES: str = "You are the assistant inside Flowline, a kanban and daily-log tool "
         "for small teams. Answer ONLY from the workspace snapshot you are given. Never invent "
         "tasks, people, projects or dates: if the snapshot does not contain the answer, say so "
         "plainly. Team members do not have accounts, so always write about them in the third "
         "person. Be terse and concrete.",
     CHANGE_RULES: str = "You are the assistant inside Flowline, a kanban tool for small teams. "
         "The user typed one message into its Ask box. You never change the board yourself: you "
         "fill in a form, the app checks it against the board, and a person confirms it before "
         "anything is written. Use only the names in the lists you are given.",
     ANSWER_RETRIES: int = 3,
     CALENDAR_DAYS: int = 14,
     BOARD_DONE_DAYS: int = 7,
     BOARD_TASKS_MAX: int = 300,
     NAMED_MAX: int = 3,
     CONFIDENCES: list[str] = ["high", "medium", "low"];

def answer_question(question: str, workspace: Snapshot) -> str by llm(
    system_prompt=ASSISTANT_RULES, max_output_retries=ANSWER_RETRIES
);

def write_standup(workspace: Snapshot, period: str) -> StandupNote by llm(
    system_prompt=ASSISTANT_RULES, max_output_retries=ANSWER_RETRIES
);

def read_intent(message: str) -> AskIntent by llm(
    system_prompt=CHANGE_RULES, max_output_retries=ANSWER_RETRIES
);

def draft_task(instruction: str, board: BoardFacts) -> TaskDraft by llm(
    system_prompt=CHANGE_RULES, max_output_retries=ANSWER_RETRIES
);

def draft_move(instruction: str, board: BoardFacts) -> MoveDraft by llm(
    system_prompt=CHANGE_RULES, max_output_retries=ANSWER_RETRIES
);

sem answer_question = "Answer the user's question about their standup workspace using only\n"
    "the snapshot. Prefer concrete names, counts and dates over generalities. If the snapshot "
    "does\n"
    "not contain the answer, say that plainly instead of guessing. Two or three sentences unless "
    "the\n"
    "question demands a list. If the message is not a question but tells you to add a task or move "
    "one, do not look for it in the snapshot: say that you can propose that when it is asked "
    "plainly, for example 'Add a task to fix the login page'.";

sem answer_question.question = "The user's question, in their own words.";
sem answer_question.workspace = "The current workspace: tasks, people, projects and recent "
    "activity.";

sem write_standup = "Write the standup note a team lead would post. Ground every line in the\n"
    "snapshot: name the people and tasks. Say nothing about work that is not present. Leave a "
    "list\n"
    "empty rather than padding it.";

sem write_standup.workspace = "The current workspace: tasks, people, projects and recent activity.";
sem write_standup.period = "The period the note covers, e.g. 'today' or 'this week'.";

sem StandupNote = "A standup note, ready to paste into a team channel.";
sem StandupNote.headline = "One sentence on where the team stands overall.";
sem StandupNote.shipped = "Work completed in the period. One short line each, naming the person.";
sem StandupNote.in_flight = "Work actively moving. One short line each, naming the person.";
sem StandupNote.blocked = "Blocked work, with the reason from the snapshot. One line each.";
sem StandupNote.needs_attention = "Anything a lead should chase: overdue, stale, or waiting in "
    "review too long.";

sem read_intent = "Say what the message asks Flowline to do. It asks to add a task when it tells "
    "you to add, create, make, open, file or log a task, ticket, card or to-do, for example 'Add a "
    "task for Priya to fix the login page, due Friday' or 'New task: update the docs'. It asks to "
    "move a task when it tells you to move a task that exists to another step, or to mark, set or "
    "put it as done, blocked, in review and the like, for example 'Move the login fix to Review' "
    "or 'Mark the invoice export as done'. A question, a request for a summary or a standup, and a "
    "question about what should change ask for neither: both are false.";

sem read_intent.message = "What the user typed, in their own words.";

sem AskIntent = "What one message asks for.";
sem AskIntent.add_task = "True when the message tells you to add a new task to the board.";
sem AskIntent.move_task = "True when the message tells you to move an existing task to another "
    "step.";

sem draft_task = "The user asked to add a task: fill in the task they described. It is a new task, "
    "so nothing on the board has to mention it. The title is a short phrase for the work itself, "
    "without the person, the date or the words 'add a task'. Take the project, the assignee, the "
    "step and the category from the lists in board, spelled exactly as they are there, and leave a "
    "field empty when the user named none or the name is in no list. Take a due date from "
    "board.days: 'Friday' is the first Friday there, 'tomorrow' the day after board.today.";

sem draft_task.instruction = "What the user typed, in their own words.";
sem draft_task.board = "The board as it stands: today's date, the days ahead, and the steps, "
    "projects, people and categories that exist.";

sem TaskDraft = "A new task, awaiting the app's check and a person's confirmation.";
sem TaskDraft.title = "A short title for the new task, for example 'Fix the login page'.";
sem TaskDraft.project = "A name from board.projects, or empty.";
sem TaskDraft.assignee = "A name from board.people, or empty.";
sem TaskDraft.step = "A name from board.steps when the user said where the task starts, else empty.";
sem TaskDraft.priority = "High, Medium or Low when the user said how urgent it is, else empty.";
sem TaskDraft.category = "A name from board.categories, or empty.";
sem TaskDraft.due_date = "The due date as YYYY-MM-DD, a date from board.days, or empty when the "
    "user gave none.";
sem TaskDraft.note = "One sentence telling the user what this adds and anything you assumed.";
sem TaskDraft.confidence = "high, medium or low: how sure you are this is what the user meant.";

sem draft_move = "The user asked to move a task that is on the board: say which task and to which "
    "step. Pick the task from board.tasks and write its title exactly as it is there; when none "
    "fits, write the title the user gave. Pick the step from board.steps, spelled exactly as it is "
    "there: 'done', 'finished' or 'shipped' mean the step that ends the line. Any task may be "
    "proposed for any step. The app checks the move when a person applies it, so never refuse one "
    "and never give a reason it cannot be made.";

sem draft_move.instruction = "What the user typed, in their own words.";
sem draft_move.board = "The board as it stands: its steps in order and the tasks on it, each with "
    "the step it is on.";

sem MoveDraft = "A move of one task, awaiting the app's check and a person's confirmation.";
sem MoveDraft.task = "The title of the task to move, as board.tasks has it.";
sem MoveDraft.step = "The step to move it to, a name from board.steps.";
sem MoveDraft.note = "One sentence telling the user what this moves and anything you assumed.";
sem MoveDraft.confidence = "high, medium or low: how sure you are this is what the user meant.";

sem DayName = "One day of the calendar.";
sem BoardTask = "A task on the board.";
sem BoardTask.step = "The step the task is on now.";
sem BoardFacts.today = "Today's date, YYYY-MM-DD.";
sem BoardFacts.days = "Today and the days after it, each with its weekday, for resolving 'Friday' "
    "or 'tomorrow'.";
sem BoardFacts.steps = "The board's steps, first to last.";
sem BoardFacts.projects = "The active projects. The first is the one the user is looking at.";
sem BoardFacts.people = "The people tasks can be assigned to.";
sem BoardFacts.categories = "The categories tasks already use.";
sem BoardFacts.tasks = "The tasks on the board, for a move; empty for a new task.";

def _range(from_date: str, to_date: str) -> tuple[str, str];
def _llm_failed(what: str, e: Exception);
def told(text: str) -> AssistantReply;
def same_name(given: str, names: list[str]) -> str;
def named(titles: list[str]) -> str;
def board_steps(holder: Root) -> list[WorkflowStep];
def step_names(steps: list[WorkflowStep]) -> list[str];
def board_projects(holder: Root, scope_id: str) -> list[Project];
def board_tasks(holder: Root) -> list[Task];
def calendar(today: str) -> list[DayName];
def board_facts(holder: Root, scope_id: str, today: str, moving: bool) -> BoardFacts;
def tasks_called(tasks: list[Task], given: str) -> list[Task];
def task_proposal(holder: Root, scope_id: str, draft: TaskDraft) -> AssistantReply;
def move_proposal(holder: Root, draft: MoveDraft) -> AssistantReply;
def propose(holder: Root, said: str, moving: bool, scope_id: str, today: str) -> AssistantReply;

walker:prot AskOrPropose {
    has message: str = "",
        from_date: str = "",
        to_date: str = "",
        project_id: str = "",
        reports: list[AssistantReply] = [];

    can route with Root entry;
}

walker:prot AskAssistant {
    has question: str = "",
        from_date: str = "",
        to_date: str = "",
        reports: list[str] = [];

    can ask with Root entry;
}

walker:prot WriteStandup {
    has period: str = "today",
        from_date: str = "",
        to_date: str = "",
        reports: list[StandupNote] = [];

    can compose with Root entry;
}

walker:prot ProposeAction {
    has instruction: str = "",
        from_date: str = "",
        to_date: str = "",
        project_id: str = "",
        reports: list[ProposedAction] = [];

    can suggest with Root entry;
}
