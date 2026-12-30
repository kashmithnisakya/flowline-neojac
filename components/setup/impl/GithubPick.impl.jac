impl countWords(row: dict[str, any]) -> str {
    if row["attached"] {
        return "Linked to a project already";
    }
    n = int(row["open_issues"]) if "open_issues" in row else 0;
    if n == 0 {
        return "Nothing open";
    }
    return "1 open issue or pull request"
        if n == 1
        else str(n) + " open issues and pull requests";
}

impl GithubPick(
    rows: list[dict[str, any]],
    picked: str,
    bring: bool,
    onPick: Callable[[str], any],
    onBring: Callable[[bool], any],
) -> JsxElement {
    return <div className="flex flex-col overflow-hidden rounded-lg border">
        <div
            role="radiogroup"
            aria-label="Repository"
            className="flex max-h-72 flex-col overflow-y-auto"
        >
            {[
                <button
                    key={r["full_name"]}
                    type="button"
                    role="radio"
                    aria-checked={r["full_name"] == picked}
                    disabled={r["attached"]}
                    data-setup-repo={r["full_name"]}
                    onClick={lambda { onPick(str(r["full_name"])); }}
                    className="flex min-h-11 items-center gap-3 border-b px-3 py-2 text-left last:border-b-0 hover:bg-bg-hover disabled:opacity-60"
                >
                    <span
                        aria-hidden="true"
                        className={"size-4 shrink-0 rounded-full border " + ("border-[5px] border-primary" if r["full_name"] == picked else "border-border-strong")}
                    />
                    <span className="min-w-0 flex-1">
                        <span className="block truncate text-ui font-medium">
                            {r["full_name"]}
                        </span>
                        <span className="meta block">{countWords(r)}</span>
                    </span>
                </button>
                for r in rows
            ]}
        </div>
        <label
            className="flex min-h-11 items-center gap-3 border-t px-3 py-2 text-ui"
        ><Switch checked={bring} onCheckedChange={lambda (v: bool) { onBring(v); }} />
            Bring its open issues in now, and new ones as they come
        </label>
    </div>;
}
