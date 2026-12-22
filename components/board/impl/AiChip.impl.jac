impl AiChip(task: TaskRow) -> JsxElement {
    if task.ai_state == "coding" {
        return <span className="ai-chip" title="A coding agent is working on it"><AiMark
                running={True}
            />
                Coding
            </span>;
    }
    if task.ai_state == "waiting" {
        return <span
            className="ai-chip"
            title="A coding agent asks before it goes on. Open the task to answer"
        ><AiMark />
                Asking
            </span>;
    }
    if task.ai_state == "queued" {
        return <span className="ai-chip" title="An AI run is queued"><AiMark />
                Queued
            </span>;
    }
    return <span hidden={True} />;
}
