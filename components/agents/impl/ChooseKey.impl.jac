impl ChooseKey(
    maker: str,
    asks: bool,
    apiKey: str,
    onType: Callable[[str], any],
    onKey: Callable[[], any],
) -> JsxElement {
    if asks {
        return <div className="grid gap-2">
            <Label htmlFor="choose-key">{maker + " API key"}</Label>
            <Input
                id="choose-key"
                type="password"
                autoComplete="off"
                placeholder="Paste your key"
                aria-describedby="choose-key-help"
                value={apiKey}
                onChange={lambda (e: any) { onType(str(e.target.value)); }}
            />
            <p id="choose-key-help" className="text-meta text-text-secondary">
                Sealed when you save it, and never shown again.
            </p>
        </div>;
    }
    return <p className="text-ui text-text-secondary">
        {"It runs on the " + maker + " key you saved. "}
        <button
            type="button"
            className="underline decoration-border-strong underline-offset-[3px] hover:text-text-primary hover:decoration-current"
            onClick={lambda { onKey() }}
        >Change key</button>
    </p>;
}
