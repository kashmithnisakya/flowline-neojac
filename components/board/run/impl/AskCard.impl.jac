impl AskCard(run: AgentRunView, onAnswered: Callable[[], any] = None) -> JsxElement {
    has picked: str = "",
        pickedFor: str = "",
        trouble: str = "",
        sending: bool = False,
        going: Ref[bool] = Ref(False),
        boxRef: Ref[any] = Ref(),
        saidRef: Ref[any] = Ref(),
        refocus: Ref[bool] = Ref(False);

    asked = run.ask;
    chosen = asked.answer or (picked if pickedFor == asked.ref else "");
    useEffect(
        lambda -> any {
            if chosen and refocus.current and saidRef.current {
                refocus.current = False;
                saidRef.current.focus();
            }
            return lambda {};
        },
        [chosen],
    );

    async def pick(optionId: str, ref: str) {
        if going.current {
            return;
        }
        going.current = True;
        sending = True;
        box: any = boxRef.current;
        held = bool(box) and box.contains(document.activeElement);
        said = "";
        try {
            said = await answerAsk(run.id, ref, optionId);
        } except Exception as e {
            said = "The answer was not sent. " + failureText(failureOf(e));
        }
        if not said {
            refocus.current = held;
            picked = optionId;
            pickedFor = ref;
        }
        trouble = said;
        sending = False;
        going.current = False;
        if onAnswered {
            onAnswered();
        }
    }

    return <div
        ref={boxRef}
        data-ask={asked.ref}
        className="grid grid-cols-1 gap-2 border-t pt-3"
    >
        <p
            className="grid grid-cols-[14px_minmax(0,1fr)] items-start gap-x-2 font-medium"
        >
            <span className="flex h-4.5 items-center">
                <ToolGlyph tool={asked.tool} />
            </span>
            <span className="break-words">{askTitle(asked)}</span>
        </p>
        <AskDiff body={asked.body} />
        {
            if chosen {
                <p
                    key="chosen"
                    ref={saidRef}
                    tabIndex={-1}
                    className="text-text-secondary outline-none"
                >{"Answered: " + answerOf(asked, chosen) + "."}</p>
            } else {
                <div
                    key="options"
                    role="group"
                    aria-label="Answer the agent"
                    className="flex flex-wrap gap-2 max-lg:gap-y-4"
                >
                    {
                        for o in asked.options {
                            <Button
                                key={o.id}
                                tabIndex={0}
                                variant="outline"
                                title={o.name or askWord(asked, o)}
                                aria-disabled={sending}
                                className="max-lg:h-11 max-lg:px-4"
                                onClick={lambda { launch(pick(o.id, asked.ref)) }}
                            >{askWord(asked, o)}</Button>
                        }
                    }
                </div>
            }
        }
        {
            if trouble {
                <p key="trouble" role="alert" className="text-meta text-text-secondary">
                    {trouble}
                </p>
            }
        }
    </div>;
}
