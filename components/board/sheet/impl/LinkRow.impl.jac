impl OpenLink(url: str) -> JsxElement {
    return <a
        href={url}
        target="_blank"
        rel="noopener"
        title="Open in a new tab"
        aria-label="Open the link in a new tab"
        className="inline-flex size-8 max-lg:size-11 shrink-0 items-center justify-center rounded-md text-muted-foreground hover:bg-accent hover:text-foreground"
    >
        <svg
            width={14}
            height={14}
            viewBox="0 0 24 24"
            fill="none"
            stroke="currentColor"
            strokeWidth={2}
            strokeLinecap="round"
            strokeLinejoin="round"
            aria-hidden="true"
        >
            <path d="M15 3h6v6" />
            <path d="M10 14 21 3" />
            <path d="M18 13v6a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2V8a2 2 0 0 1 2-2h6" />
        </svg>
    </a>;
}

impl LinkRow(
    label: str,
    aria: str,
    placeholder: str,
    value: str,
    onChange: Callable[[str], any],
    state: str = "",
    error: str = "",
) -> JsxElement {
    return <PropRow label={label}>
        <div className="flex items-center">
            <Input
                aria-label={aria}
                className={GHOST_INPUT + " min-w-0 flex-1 num text-meta md:text-meta"}
                placeholder={placeholder}
                aria-invalid={"true" if error else "false"}
                value={value}
                onChange={lambda (e: any) { onChange(e.target.value) }}
            />
            {
                if state {
                    <span
                        key="state"
                        className="shrink-0 px-1 text-meta text-muted-foreground"
                        title={label + " " + state}
                    >{state}</span>
                }
            }
            {
                if value.strip() and not error {
                    <OpenLink key="open" url={value.strip()} />
                }
            }
        </div>
        {
            if error {
                <p
                    key="error"
                    role="alert"
                    className="px-2 pt-1 text-meta text-destructive"
                >{error}</p>
            }
        }
    </PropRow>;
}
