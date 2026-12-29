impl AiLimitRow(
    dailyTokens: int, tokensToday: int, defaultModel: str, onSaved: Callable[[], any]
) -> JsxElement {
    has budget: str = str(dailyTokens),
        editing: bool = False,
        kept: bool = False,
        saving: bool = False;

    async def save {
        wanted = budget.strip();
        if saving or wanted == str(dailyTokens) {
            return;
        }
        if wanted == "" {
            budget = str(dailyTokens);
            return;
        }
        tokens = int(wanted);
        saving = True;
        try {
            result = await (
                root spawn SaveAiLimits(default_model=defaultModel, daily_tokens=tokens)
            );
            answer: any = result.reports[0] if result.reports else None;
            if answer and answer["ok"] {
                kept = True;
                window.setTimeout(lambda { kept = False; }, 2000);
                await onSaved();
            } else {
                toast.error(
                    answer["message"] if answer else "Could not save the limit"
                );
                budget = str(dailyTokens);
            }
        } except Exception as e {
            toast.error("Could not save the limit");
        }
        saving = False;
    }

    shown: any = int(budget) if budget else 0;
    return <div className="not-first:border-t">
        <SettingRow
            label="Daily token limit"
            hint={"Runs stop for the day at the limit. " + str(tokensToday) + " used today."}
            htmlFor="ai-limit"
        >
            <div className="flex items-center gap-2">
                <span aria-live="polite" className="inline-flex size-4 text-success">
                    {
                        if kept {
                            <svg
                                key="kept"
                                viewBox="0 0 16 16"
                                fill="none"
                                stroke="currentColor"
                                strokeWidth={2}
                                role="img"
                                aria-label="Saved"
                            ><path d="m3.5 8.5 3 3 6-7" /></svg>
                        }
                    }
                </span>
                <Input
                    id="ai-limit"
                    type="text"
                    inputMode="numeric"
                    className="num h-8 w-32 text-right"
                    value={budget if editing else shown.toLocaleString("en-US")}
                    aria-busy={saving}
                    onFocus={lambda { editing = True; }}
                    onChange={lambda (e: any) {
                        typed = str(e.target.value);
                        budget = "".join([c for c in typed if c in "0123456789"]);
                    }}
                    onBlur={lambda {
                        editing = False;
                        launch(save());
                    }}
                    onKeyDown={lambda (e: any) {
                        if e.key == "Enter" {
                            e.target.blur();
                        }
                    }}
                />
            </div>
        </SettingRow>
    </div>;
}
