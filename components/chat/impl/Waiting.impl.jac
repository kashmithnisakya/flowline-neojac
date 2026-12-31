impl waitedText(seconds: int) -> str {
    if seconds < 60 {
        return str(seconds) + " s";
    }
    return str(Math.floor(seconds / 60)) + " min " + str(seconds % 60) + " s";
}

impl Waiting(label: str, onStop: Callable[[], any], roomy: bool = False) -> JsxElement {
    has seconds: int = 0;

    useEffect(
        lambda -> any {
            began = Date.now();
            timer = window.setInterval(
                lambda { seconds = Math.floor((Date.now() - began) / 1000); }, 1000
            );
            return lambda { window.clearInterval(timer); };
        },
        [],
    );

    return <div
        data-chat-waiting="true"
        className="flex items-center gap-2 text-muted-foreground"
    >
        <AiMark running={True} />
        <span>{label}</span>
        {
            if seconds >= WAIT_SHOWN_AFTER {
                <span
                    key="for"
                    data-chat-waited="true"
                    aria-hidden="true"
                    className="num text-subtle"
                >{waitedText(seconds)}</span>
            }
        }
        <Button
            variant="ghost"
            size="sm"
            className={"ml-auto text-foreground " + ("h-10 px-3" if roomy else "")}
            onClick={lambda { onStop() }}
        >
            Stop
        </Button>
    </div>;
}
