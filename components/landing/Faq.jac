"""The landing page's questions and answers, each true of the app as it is today."""

obj QA {
    has q: str,
        a: str;
}

glob FAQS: list[QA] = [
    QA(
        q="Can I change the steps?",
        a="No. Flowline sets the line: seven steps from Incoming to Done, each owned "
            "by one of four roles. A workspace set up before keeps its own steps, read "
            "only.",
    ),
    QA(
        q="Which agent runs the work?",
        a="Claude or Codex, over the Agent Client Protocol, in a sandbox on your "
            "Flowline server. Each runs on your workspace's own key: Anthropic's for "
            "Claude, OpenAI's for Codex. Pick one for every role, or one for a single "
            "role. Nothing runs until you add a key and start your agents, and "
            "removing it stops them. A run on Building changes files in its own copy "
            "of the repository and, once you say yes to its change, pushes a branch "
            "and opens a pull request. A run on any other step reads the code and "
            "cannot change it.",
    ),
    QA(
        q="What does the AI see?",
        a="An agent, only for a task it runs on, sees the task's title, notes and "
            "checklist, its own skill file, and the files it reads and what its "
            "commands print in its copy of the task's repository, inside a sandbox. "
            "Its run goes to the maker of the agent you picked, Anthropic or OpenAI, "
            "on your workspace's own key. The chat, when you use it, runs on Claude: "
            "it sees what you type and what its agent reads through Flowline's tools "
            "(and, if you switch it on, a copy of the repository), and goes to "
            "Anthropic on your Anthropic key.",
    ),
    QA(
        q="Can I ask about the work?",
        a="Yes. The chat in the corner talks to a coding agent that reads your "
            "workspace through Flowline's tools. It only reads: it moves no task and "
            "changes no file.",
    ),
    QA(
        q="Can I run my own server?",
        a="Yes. Flowline is open source under the MIT license and runs as one program "
            "beside a Postgres database, with each workspace its own isolated graph. "
            "Agents and the chat also need a sandbox host on that server.",
    ),
    QA(
        q="Do my teammates need their own accounts?",
        a="No. One account runs the workspace, and Flowline tracks no people: a task's "
            "role is the owner of the step it is on.",
    ),
    QA(
        q="Can two people manage the same workspace?",
        a="Not yet. Today one account is one workspace.",
    ),
    QA(
        q="Can we import from another tool?",
        a="Only from GitHub: issues from the repositories you connect become tasks. "
            "Everything else starts clean.",
    ),
    QA(
        q="Is there Slack, Teams or a mobile app?",
        a="Not today. The web app works on a phone.",
    ),
];

def:pub Faq -> JsxElement;
