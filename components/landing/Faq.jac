"""The landing page's questions and answers, each true of the app as it is today."""

obj QA {
    has q: str,
        a: str;
}

glob FAQS: list[QA] = [
    QA(
        q="What does the AI see?",
        a="An agent, only while AI is on and only for a task it runs on, sees the task's title, "
            "notes and checklist, its own prompt, and the files it reads in its copy of the task's "
            "repository, inside a sandbox. Its run goes to Anthropic on your workspace's own key. "
            "Ask, when you use it, sees a summary of the workspace: counts, blocked, overdue, "
            "aging and in-review tasks, projects and recent log lines, and goes to the model your "
            "server is set up with.",
    ),
    QA(
        q="Where does my data live?",
        a="Flowline is open source under the MIT license. Each workspace is its own isolated "
            "graph, and you can run your own server.",
    ),
    QA(
        q="Do my teammates need their own accounts?",
        a="No. One account runs the workspace, and Flowline tracks no people: a task's role is the "
            "owner of the step it is on.",
    ),
    QA(
        q="Can two people manage the same workspace?",
        a="Not yet. Today one account is one workspace.",
    ),
    QA(
        q="Can we import from another tool?",
        a="Only from GitHub: issues from the repositories you connect become tasks. Everything "
            "else starts clean.",
    ),
    QA(q="Is there Slack, Teams or a mobile app?", a="Not today. The web app works on a phone."),
];

def:pub Faq -> JsxElement;
