impl WhatIsSent(roomy: bool = False) -> JsxElement {
    return <div
        className={"flex flex-col gap-2 " + ("max-w-[66ch] text-reading leading-[22px]" if roomy else "text-ui")}
    >
        <p className="font-medium">
                For an agent, only while it runs on a task:
            </p>
        <ul className="flex list-disc flex-col gap-1.5 pl-5">
            <li>The task's title, notes and checklist.</li>
            <li>The agent's prompt and rules.</li>
            <li>
                    The files the agent reads in its copy of the task's repository, inside a sandbox.
                </li>
        </ul>
        <p className="font-medium">For the chat, while you use it:</p>
        <ul className="flex list-disc flex-col gap-1.5 pl-5">
            <li
            >What you type, and what the chat's agent reads through Flowline's tools: tasks, projects, the flow line and the log.</li>
            <li
            >With the repository switched on, the files it reads in its copy of the project's repository, inside a sandbox.</li>
        </ul>
        <p className="max-w-[66ch] text-meta text-text-tertiary">
                Both go to Anthropic on your workspace's own key. The chat does not depend on the AI agents switch.
            </p>
    </div>;
}
