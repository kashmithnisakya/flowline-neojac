impl StepTasksPanel(
    step: StepView,
    tasks: list[TaskRow],
    loading: bool,
    scope: str,
    className: str = "",
    place: str = "",
    total: int = 0,
    hasMore: bool = False,
    loadingMore: bool = False,
    closable: bool = True,
    onMore: Callable[[], any] = None,
    onOpenTask: Callable[[str], any] = None,
    onClose: Callable[[], any] = None,
) -> JsxElement {
    count = total if total > len(tasks) else len(tasks);
    return <aside
        aria-label={step.name}
        data-panel="step-tasks"
        className={"pointer-events-auto flex max-h-full min-h-0 flex-col bg-card " + className}
        onClick={lambda (e: MouseEvent) { e.stopPropagation(); }}
    >
        <StepSheetHead
            step={step}
            place={place}
            closable={closable}
            onClose={onClose}
        />
        <div
            className="flex min-h-0 flex-1 flex-col gap-6 overflow-y-auto px-4 pt-4 pb-6"
        >
            {
                if step.blurb {
                    <p key="blurb" className="text-ui text-text-secondary">
                        {sentence(step.blurb)}
                    </p>
                }
            }
            <StepTaskList
                tasks={tasks}
                count={count}
                loading={loading}
                scope={scope}
                today={todayIso()}
                hasMore={hasMore}
                loadingMore={loadingMore}
                onMore={onMore}
                onOpenTask={onOpenTask}
            />
            {
                if len(step.ai) > 0 {
                    <StepAiCard key="ai" names={step.ai} />
                }
            }
            <StepFacts step={step} />
        </div>
    </aside>;
}
