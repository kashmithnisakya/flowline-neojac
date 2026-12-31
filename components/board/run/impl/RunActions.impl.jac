impl RunActions(
    run: AgentRunView,
    busy: bool,
    onRetry: Callable[[str], any],
    onCancel: Callable[[str], any],
) -> JsxElement {
    again = run.kind != "" and run.status in ["failed", "skipped", "cancelled"];
    stoppable = run.status == "queued"
        or (run.status in ["running", "waiting"] and not run.cancel);
    return <div
        className="flex items-center gap-2"
        hidden={not (run.review_url or again or stoppable)}
    >
        {
            if run.review_url {
                <a
                    key="link"
                    href={run.review_url}
                    target="_blank"
                    rel="noreferrer"
                    className="text-meta text-text-secondary underline underline-offset-2 hover:text-text-primary"
                >
                    View on GitHub
                </a>
            }
        }
        {
            if again {
                <Button
                    key="retry"
                    tabIndex={0}
                    size="xs"
                    variant="outline"
                    className="max-lg:h-11 max-lg:px-4"
                    disabled={busy}
                    onClick={lambda { onRetry(run.id) }}
                >
                    Retry
                </Button>
            }
        }
        {
            if stoppable {
                <Button
                    key="cancel"
                    tabIndex={0}
                    size="xs"
                    variant="ghost"
                    className="ml-auto max-lg:h-11 max-lg:px-4"
                    disabled={busy}
                    onClick={lambda { onCancel(run.id) }}
                >
                    Cancel
                </Button>
            }
        }
    </div>;
}
