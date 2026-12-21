impl ScopePick(only: bool, total: int, onOnly: Callable[[bool], any]) -> JsxElement {
    scopes: list[list[any]] = [
        [False, "All " + countWord(total) + " agents"],
        [True, "Only this role"],
    ];
    segment = "h-6 rounded-[5px] px-3 text-ui whitespace-nowrap transition-colors ";
    return <div className="grid gap-2">
        <Label id="choose-scope">Use it for</Label>
        <div className="flex h-8 items-center">
            <div
                role="group"
                aria-labelledby="choose-scope"
                className="inline-flex h-7 w-fit gap-0.5 rounded-[7px] bg-bg-hover p-0.5"
            >
                {
                    for s in scopes {
                        <button
                            key={s[1]}
                            type="button"
                            tabIndex={0}
                            aria-pressed={only == s[0]}
                            className={segment + ("bg-card font-medium text-text-primary ring-1 ring-border" if only == s[0] else "text-text-secondary hover:text-text-primary")}
                            onClick={lambda { onOnly(bool(s[0])); }}
                        >{s[1]}</button>
                    }
                }
            </div>
        </div>
    </div>;
}
