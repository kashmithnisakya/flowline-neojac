impl AiSentRow(maker: str) -> JsxElement {
    has shown: bool = False;
    return <div data-sent="">
        <button
            type="button"
            aria-expanded={shown}
            aria-controls="ai-sent"
            className="flex min-h-12 w-full items-center gap-3 px-4 py-2 text-left hover:bg-bg-hover"
            onClick={lambda { shown = not shown; }}
        >
            <span className="min-w-0 flex-1">
                <span className="block text-ui font-medium">What is sent</span>
                <span className="block text-meta text-text-secondary">
                    The task, the agent's skill file and the files it reads
                </span>
            </span>
            <PageIcon
                name="forward"
                className={"text-text-tertiary transition-transform motion-reduce:transition-none " + ("rotate-90" if shown else "")}
            />
        </button>
        {
            if shown {
                <div key="sent" id="ai-sent" className="border-t px-4 py-3">
                    <WhatIsSent maker={maker} />
                </div>
            }
        }
    </div>;
}
