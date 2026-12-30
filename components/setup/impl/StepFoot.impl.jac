impl StepFoot(
    act: str,
    busy: bool,
    onAct: Callable[[], any],
    skipLabel: str = "",
    onSkip: Callable[[], any] = None,
    onBack: Callable[[], any] = None,
) -> JsxElement {
    return <div className="flex flex-wrap items-center gap-x-2 gap-y-2">
        {
            if act {
                <Button
                    key="act"
                    data-setup-act="true"
                    disabled={busy}
                    onClick={lambda { launch(onAct()); }}
                >
                    {
                        if busy {
                            <Spinner key="sp" />
                        }
                    }
                    {act}
                </Button>
            }
        }
        {
            if skipLabel {
                <Button
                    key="skip"
                    variant="ghost"
                    data-setup-skip="true"
                    disabled={busy}
                    onClick={lambda { launch(onSkip()); }}
                >{skipLabel}</Button>
            }
        }
        {
            if onBack {
                <Button
                    key="back"
                    variant="ghost"
                    data-setup-back="true"
                    className="ml-auto"
                    disabled={busy}
                    onClick={lambda { onBack(); }}
                >Back</Button>
            }
        }
    </div>;
}
