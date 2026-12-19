impl StepHandOff -> JsxElement {
    return <div className="dark border-y bg-bg-sidebar text-foreground">
        <div className="lp-wrap">
            <SpineStep anchor="ai" tone="lp-step-ai">
                <div className="mb-10 max-w-[760px]">
                    <StepCopy
                        label="Step 3, hand off"
                        body="Give a step an AI agent and it runs when a task lands there, in a sandbox of its own. The chat reads the workspace through Flowline's own tools and answers with the tasks it used."
                    >
                            Hand a step to AI.
                            <br />
                            Keep the decision.
                        </StepCopy>
                </div>
                <HandOffCards />
                <ul className="lp-facts mt-8 gap-x-8 gap-y-2.5 text-reading">
                    <li>Agents stay off until you turn them on</li>
                    <li>
                            An agent works in its own copy of the repository, in a sandbox
                        </li>
                    <li>The chat reads your work and changes nothing</li>
                    <li>Agents run on your workspace's own Anthropic key</li>
                </ul>
            </SpineStep>
        </div>
    </div>;
}
