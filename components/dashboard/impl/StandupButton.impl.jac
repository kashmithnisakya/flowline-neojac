impl StandupButton(className: str = "") -> JsxElement {
    return <button
        type="button"
        data-standup="1"
        className={"inline-flex h-8 items-center gap-1.5 rounded-md border border-dashed border-ai bg-ai-wash px-3 text-ui font-medium whitespace-nowrap text-ai outline-none transition-colors focus-visible:ring-2 focus-visible:ring-ring " + className}
        onClick={lambda { openChat(STANDUP_PROMPT); }}
    ><AiMark />
            Write today's standup
        </button>;
}
