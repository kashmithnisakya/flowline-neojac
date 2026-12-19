impl LimitsCard(
    models: list[list[str]],
    defaultModel: str,
    dailyTokens: int,
    tokensToday: int,
    busy: bool,
    onSave: Callable[[str, int], any],
) -> JsxElement {
    has model: str = defaultModel,
        budget: str = str(dailyTokens);
    return <section className="surface flex flex-col gap-3 p-4" aria-label="Defaults and limits">
        <h3 className="text-section font-semibold">Defaults and limits</h3>
        <div className="grid gap-3 sm:grid-cols-2">
            <div className="grid content-start gap-2">
                <Label htmlFor="lim-model">Default model for new agents</Label>
                <PickMenu
                    id="lim-model"
                    value={model}
                    options={[["", "None"]] + models}
                    onPick={lambda (picked: str) { model = picked; }}
                />
            </div>
            <div className="grid content-start gap-2">
                <Label htmlFor="lim-budget">Daily token budget</Label>
                <Input
                    id="lim-budget"
                    type="number"
                    value={budget}
                    onChange={lambda (e: any) { budget = e.target.value; }}
                />
                <p className="num meta">
                    {str(tokensToday) + " used today. Runs stop for the day at the budget."}
                </p>
            </div>
        </div>
        <div>
            <Button
                variant="outline"
                disabled={busy}
                onClick={lambda { onSave(model, int(budget)) }}
            >
                    Save limits
                </Button>
        </div>
    </section>;
}
