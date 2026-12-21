impl StepAiCard(names: list[str]) -> JsxElement {
    return <section
        aria-label="AI on this step"
        className="flex flex-col gap-2 rounded-xl border bg-card p-3 text-ui"
    >
        <div className="flex min-w-0 items-center gap-2 text-ui font-semibold">
            <AiMark />
            <span className="min-w-0 truncate">{", ".join(names)}</span>
        </div>
        <p className="text-meta text-text-secondary">
                Runs on its own when a task lands on this step.
            </p>
        <Link
            to="/ai"
            className="text-meta underline decoration-border-strong underline-offset-[3px] hover:decoration-current"
        >
                Edit the agent
            </Link>
    </section>;
}
