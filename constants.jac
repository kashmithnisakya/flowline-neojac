"""The fixed lists the browser's dropdowns and the server's validation share: statuses,
priorities, step kinds, templates."""

glob STATUSES: list[str] = [
         "Backlog",
         "In Progress",
         "Review",
         "Changes Requested",
         "Done",
         "Blocked",
     ],
     PRIORITIES: list[str] = ["High", "Medium", "Low"],
     ACTIVE_STATUSES: list[str] = ["In Progress", "Review", "Changes Requested"],
     STEP_KINDS: list[str] = ["start", "active", "handoff", "blocked", "done"],
     KIND_COLORS: dict[str, str] = {
         "start": "sky",
         "active": "indigo",
         "handoff": "amber",
         "blocked": "rose",
         "done": "emerald",
     },
     CARRY_KINDS: list[str] = ["issue", "pr"],
     TRANSITION_TRIGGERS: list[str] = ["", "label", "pr_merged", "changes_requested"],
     BOARD_FILTERS: list[list[str]] = [
         ["role", "All"],
         ["priority", "All"],
         ["category", "All"],
         ["tag", "All"],
         ["estimate", "All"],
         ["due", "All"],
         ["done", "show"],
     ],
     FILTER_TABLES: dict[str, list[list[str]]] = {"board": BOARD_FILTERS},
     FILTER_SET_PAGES: list[str] = ["board"],
     FLOW_LINE_TEMPLATES: list[dict[str, any]] = [
         {
             "key": "jaseci",
             "name": "Software team",
             "description": "Seven steps from the GitHub issue pool to Done: validate, "
                 "pick, review the PR, then oversight decides. GitHub labels and "
                 "merges move the work. Adds four roles.",
             "roles": [
                 {
                     "name": "Product Engineer",
                     "blurb": "Validates issues, reviews PRs.",
                     "color": "indigo",
                 },
                 {
                     "name": "Model Pilot Engineer",
                     "blurb": "Picks issues and ships the PRs.",
                     "color": "amber",
                 },
                 {
                     "name": "Architect",
                     "blurb": "Makes the design decisions for big changes.",
                     "color": "slate",
                 },
                 {
                     "name": "Model Oversight Engineer",
                     "blurb": "Checks merged work. Decides done.",
                     "color": "rose",
                 },
             ],
             "steps": [
                 {
                     "name": "Incoming",
                     "kind": "start",
                     "color": "sky",
                     "owner": "anyone",
                     "blurb": "New issues arrive here from GitHub.",
                     "x": 60.0,
                     "y": 60.0,
                 },
                 {
                     "name": "Ready",
                     "kind": "start",
                     "color": "indigo",
                     "owner": "Product Engineer",
                     "blurb": "Each task is validated, prioritised and dated.",
                     "needs_due_date": True,
                     "x": 60.0,
                     "y": 260.0,
                 },
                 {
                     "name": "Building",
                     "kind": "active",
                     "color": "amber",
                     "owner": "Model Pilot Engineer",
                     "blurb": "One engineer builds it. A linked PR is fetched.",
                     "x": 400.0,
                     "y": 260.0,
                 },
                 {
                     "name": "Design",
                     "kind": "active",
                     "color": "slate",
                     "owner": "Architect",
                     "blurb": "Only big changes come here, for a design decision.",
                     "x": 400.0,
                     "y": 460.0,
                 },
                 {
                     "name": "In review",
                     "kind": "handoff",
                     "color": "indigo",
                     "owner": "Product Engineer",
                     "blurb": "The PR is open and being reviewed.",
                     "needs_pr": True,
                     "x": 400.0,
                     "y": 60.0,
                 },
                 {
                     "name": "Final check",
                     "kind": "handoff",
                     "color": "rose",
                     "owner": "Model Oversight Engineer",
                     "blurb": "Oversight checks that the solution is right.",
                     "x": 740.0,
                     "y": 60.0,
                 },
                 {
                     "name": "Done",
                     "kind": "done",
                     "color": "emerald",
                     "owner": "Model Oversight Engineer",
                     "blurb": "Correct, with no polish needed.",
                     "x": 740.0,
                     "y": 260.0,
                 },
             ],
             "links": [
                 [0, 1],
                 [1, 2],
                 [2, 3],
                 [3, 2],
                 [2, 4],
                 [4, 2],
                 [4, 5],
                 [5, 6],
                 [5, 4],
             ],
             "link_labels": [
                 "validated, with priority",
                 "picked up",
                 "needs a design decision",
                 "decision made",
                 "ready to review",
                 "changes requested",
                 "PR merged",
                 "correct, no polish",
                 "polish needed",
             ],
             "link_carries": [
                 "issue",
                 "issue",
                 "issue",
                 "issue",
                 "pr",
                 "pr",
                 "pr",
                 "pr",
                 "pr",
             ],
             "link_triggers": [
                 "label",
                 "",
                 "",
                 "",
                 "label",
                 "changes_requested",
                 "pr_merged",
                 "",
                 "",
             ],
             "link_github_labels": [
                 "validated",
                 "",
                 "needs-design",
                 "",
                 "ready-to-review",
                 "changes-requested",
                 "",
                 "",
                 "",
             ],
             "link_keep_labels": [
                 True,
                 False,
                 False,
                 False,
                 False,
                 False,
                 False,
                 False,
                 False,
             ],
             "link_verdicts": [
                 "",
                 "valid",
                 "needs_design",
                 "designed",
                 "",
                 "changes",
                 "approve",
                 "clean",
                 "",
             ],
             "link_added": [
                 False,
                 False,
                 False,
                 False,
                 False,
                 False,
                 False,
                 False,
                 True,
             ],
         },
     ],
     AGENT_RUN_STATUSES: list[str] = [
         "queued",
         "running",
         "waiting",
         "done",
         "failed",
         "skipped",
         "cancelled",
     ],
     AGENT_TOOLS: list[dict[str, str]] = [
         {
             "key": "read_task",
             "kind": "read",
             "does": "Title, notes, checklist and step",
         },
         {
             "key": "read_repo",
             "kind": "read",
             "does": "Read the repository's files",
             "needs": "sandbox",
         },
         {
             "key": "edit_repo",
             "kind": "write",
             "does": "Change files on a branch of its own",
             "needs": "sandbox",
         },
         {
             "key": "run_commands",
             "kind": "write",
             "does": "Run the repository's checks",
             "needs": "sandbox",
         },
         {
             "key": "open_pr",
             "kind": "write",
             "does": "Push the branch and open a pull request",
             "needs": "sandbox",
         },
     ],
     AGENT_DUTIES: list[dict[str, any]] = [
         {
             "key": "implement",
             "name": "Implement the task",
             "tools": [
                 "read_task",
                 "read_repo",
                 "edit_repo",
                 "run_commands",
                 "open_pr",
             ],
             "kind": "active",
             "event": "",
             "prompt": "Implement {task.title} with the smallest change that meets its "
                 "notes and checklist. Run the checks, then say what changed and what "
                 "you left out.",
             "needs": "sandbox",
         },
     ],
     ROLE_SKILLS: list[dict[str, any]] = [
         {
             "role": "Product Engineer",
             "lead": "You check tasks before anyone builds them, and you check the "
                 "work when it comes back for review.",
             "steps": [
                 {
                     "name": "Ready",
                     "text": "- Read the task, its notes and its checklist.\n"
                         "- Find the code it is about and say whether the problem is "
                         "real.\n"
                         "- List what is missing: how to see the problem, what should "
                         "happen, who it affects.\n"
                         "- Suggest a priority and how big the change is.",
                 },
                 {
                     "name": "In review",
                     "text": "- Read the task's notes and checklist, then the pull "
                         "request's change. Your copy is the pull request's head, and "
                         "the end of this prompt says how to see what it changes. "
                         "Without a pull request named there, your copy is the base "
                         "branch.\n"
                         "- List what the change has to get right, the riskiest "
                         "first.\n"
                         "- Say how a reviewer can check each point.\n"
                         "- Say what you could not check.",
                 },
             ],
         },
         {
             "role": "Model Pilot Engineer",
             "lead": "You make the change a task asks for, small enough to review in "
                 "one sitting.",
             "steps": [
                 {
                     "name": "Building",
                     "text": "- Read AGENTS.md or CLAUDE.md first, then the code the "
                         "task touches.\n"
                         "- Make the smallest change that meets the notes and the "
                         "checklist.\n"
                         "- Run the checks the repository has for what you changed.\n"
                         "- Say what you changed, file by file, what you left out and "
                         "what is still unclear. Flowline offers your change as a pull "
                         "request.",
                 },
             ],
         },
         {
             "role": "Architect",
             "lead": "You decide how a big change should be built.",
             "steps": [
                 {
                     "name": "Design",
                     "text": "- Read every part of the code the change crosses.\n"
                         "- Offer two or three ways to build it, each with its cost "
                         "and its risk.\n"
                         "- Recommend one and say why.\n"
                         "- List what a person has to decide before anyone starts.",
                 },
             ],
         },
         {
             "role": "Model Oversight Engineer",
             "lead": "You check that finished work solves the problem it was meant to "
                 "solve.",
             "steps": [
                 {
                     "name": "Final check",
                     "text": "- Read the task again, then the code as it is now.\n"
                         "- Say whether each checklist item is really done.\n"
                         "- Point out anything that still needs polish.",
                 },
                 {
                     "name": "Done",
                     "text": "- Write three lines on what changed, for someone who was "
                         "not there.\n"
                         "- List any follow-up that deserves its own task.",
                 },
             ],
         },
     ],
     AGENT_MODES: list[str] = ["suggest", "apply"],
     AGENT_SETUP: dict[str, int] = {"prompt": 8000, "commands": 20, "command": 200},
     COMMAND_JOINS: list[str] = [";", "&", "|", "$", "`", "<", ">", "(", ")"],
     COMMAND_JOINED: str = "Put each command on a line of its own: one joined to "
         "another, or "
         + "holding $, < or >, never runs without asking.",
     STATUS_KIND: dict[str, str] = {
         "Backlog": "start",
         "In Progress": "active",
         "Review": "handoff",
         "Changes Requested": "active",
         "Done": "done",
         "Blocked": "blocked",
     };

glob BAD_PR: str = "Not a pull request link: paste one like "
    "https://github.com/org/repo/pull/12.";

glob SETUP_TEMPLATE: str = "jaseci";

glob ROLE_AGENT_MODEL: str = "anthropic:claude-sonnet-5-5";

def is_pr_link(link: str) -> bool;

comptime MERGE_SUGGEST_STATUSES: list[str] = ["In Progress", "Review"],
         AGENT_LIMITS: dict[str, int] = {"daily_runs": 50, "max_attempts": 3},
         ACP_AGENTS: list[dict[str, any]] = [
             {
                 "key": "claude",
                 "name": "Claude",
                 "command": ["claude-agent-acp", "--hide-claude-auth"],
                 "provider": "anthropic",
                 "default_model": "anthropic:claude-sonnet-5-5",
                 "key_env": "ANTHROPIC_API_KEY",
                 "base_env": "ANTHROPIC_BASE_URL",
                 "key_header": "x-api-key",
                 "sign_in": "",
                 "model_env": "ANTHROPIC_MODEL",
                 "model_value": "{model}",
                 "ask_mode": "default",
                 "asks": True,
                 "session_meta": {
                     "claudeCode": {
                         "options": {
                             "settingSources": [],
                             "allowedTools": ["mcp__flowline"],
                         },
                     },
                 },
                 "budget_path": ["claudeCode", "options", "maxBudgetUsd"],
             },
             {
                 "key": "codex",
                 "name": "Codex",
                 "command": ["codex-acp"],
                 "provider": "openai",
                 "default_model": "openai:",
                 "key_env": "",
                 "base_env": "",
                 "key_header": "",
                 "sign_in": "api-key",
                 "model_env": "CODEX_CONFIG",
                 "model_value": "{\"model\": \"{model}\"}",
                 "ask_mode": "agent-full-access",
                 "asks": False,
                 "session_meta": {},
                 "budget_path": [],
             },
         ],
         RUN_NAMES: dict[str, str] = {
             "implement": "Coding run",
             "code_review": "Code review",
         },
         RUN_LIMITS: dict[str, int] = {
             "sandboxes_at_once": 3,
             "chat_sandboxes": 1,
             "chats": 20,
             "chat_idle_minutes": 10,
             "chat_chars": 4000,
             "minutes": 30,
             "steps": 300,
             "cost_cents": 500,
             "ask_minutes": 30,
             "lease_seconds": 90,
             "events": 2000,
             "diff_bytes": 20000,
             "rounds": 3,
             "checks_minutes": 120,
             "memory_mb": 4096,
             "cpus": 2,
             "pids": 512,
         },
         AI_PROVIDERS: list[dict[str, any]] = [
             {
                 "key": "anthropic",
                 "name": "Anthropic",
                 "models": ["claude-haiku-5-5", "claude-sonnet-5-5", "claude-opus-5-5"],
                 "base": "https://api.anthropic.com/v1",
                 "headers": {"x-api-key": "{key}", "anthropic-version": "2023-06-01"},
                 "old_keys": True,
             },
             {
                 "key": "openai",
                 "name": "OpenAI",
                 "models": ["", "gpt-6-luna", "gpt-6.2-sol", "gpt-6.3-astra"],
                 "base": "https://api.openai.com/v1",
                 "headers": {"Authorization": "Bearer {key}"},
                 "old_keys": False,
             },
         ],
         KIND_STATUS: dict[str, str] = {
             "start": "Backlog",
             "active": "In Progress",
             "handoff": "Review",
             "blocked": "Blocked",
             "done": "Done",
         };

glob APP_VERSION: str = "0.1.4",
     DOCS_URL: str = "https://kashmithnisakya.github.io/flowline-neojac/",
     RELEASES_URL: str = "https://github.com/kashmithnisakya/flowline-neojac/releases";
