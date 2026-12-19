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
        <p className="font-medium">For Ask, each time you use it:</p>
        <p>
                A summary of the workspace: its counts, blocked, overdue, aging and in-review tasks, projects and recent log lines.
            </p>
        <p className="max-w-[66ch] text-meta text-text-tertiary">
                An agent's run goes to Anthropic on your workspace's own key. Ask goes to the model this Flowline server is set up with, and does not depend on the AI agents switch.
            </p>
    </div>;
}
