impl WhatIsSent -> JsxElement {
    makers = [
        str(makerOf(str(a["key"]))["name"]) + " for " + str(a["name"])
        for a in ACP_AGENTS
    ];
    return <div className="flex flex-col gap-2 text-ui">
        <p className="font-medium">
                For an agent, only while it runs on a task:
            </p>
        <ul className="flex list-disc flex-col gap-2 pl-6">
            <li>The task's title, notes and checklist.</li>
            <li>The agent's skill file.</li>
            <li
            >The files the agent reads in its copy of the task's repository, and what its commands print, inside a sandbox.</li>
        </ul>
        <p className="font-medium">What an agent may do:</p>
        <ul data-agent-may="true" className="flex list-disc flex-col gap-2 pl-6">
            <li
            >On Building, change files in its copy and run commands. On every other step, read its copy and never change it.</li>
            {
                for a in ACP_AGENTS {
                    <li key={a["key"]}>{asksWords(str(a["name"]), bool(a["asks"]))}</li>
                }
            }
            <li
            >Flowline shows you the whole change. Once you say yes, it pushes a branch of its own and opens a pull request, with its GitHub App.</li>
            <li
            >Everyone who signs in to this workspace sees the change on the task, even someone who cannot open the repository.</li>
        </ul>
        <p className="font-medium">For the chat, while you use it:</p>
        <ul className="flex list-disc flex-col gap-2 pl-6">
            <li
            >What you type, and what the chat's agent reads through Flowline's tools: tasks, projects, the flow line and the log.</li>
            <li
            >With the repository switched on, the files it reads in its copy of the project's repository, inside a sandbox.</li>
            <li
            >The chat creates a task, moves one or sets its due date or pull request link when you ask it to. It changes no file.</li>
        </ul>
        <p className="max-w-[66ch] text-meta text-text-tertiary">
            {"An agent's part goes to its maker: "
                + ", ".join(makers)
                + ". The chat's goes to "
                + str(makerOf(CHAT_AGENT)["name"])
                + ". Each on your workspace's own key, and each bills you."}
        </p>
    </div>;
}

impl asksWords(name: str, asks: bool) -> str {
    if asks {
        return name
            + " runs commands that only read without asking, and asks on the task "
                "before anything "
            + "else. Off Building, that ask is refused.";
    }
    return name + " asks nothing before an edit or a command: the sandbox holds it.";
}
