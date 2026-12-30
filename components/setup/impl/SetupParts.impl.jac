impl StepTitle(title: str, sub: str = "") -> JsxElement {
    return <div>
        <h1
            className="text-page font-semibold tracking-[-0.02em] text-balance [overflow-wrap:anywhere]"
        >{title}</h1>
        {
            if sub {
                <p key="sub" className="mt-1 text-reading text-text-secondary">{sub}</p>
            }
        }
    </div>;
}

impl SetupField(
    id: str,
    label: str,
    value: str,
    placeholder: str,
    hint: str,
    error: str,
    onChange: Callable[[str], any],
    autoComplete: str = "off",
    first: bool = False,
    mono: bool = False,
) -> JsxElement {
    noteId = id + ("-error" if error else "-hint");
    return <div className="grid gap-2">
        <Label htmlFor={id} className="text-ui font-medium">{label}</Label>
        <Input
            id={id}
            value={value}
            autoComplete={autoComplete}
            aria-invalid={error != ""}
            aria-describedby={noteId}
            onChange={lambda (e: any) { onChange(e.target.value) }}
            placeholder={placeholder}
            autoFocus={first}
            spellCheck={not mono}
            className={"h-10 font-mono" if mono else "h-10"}
        />
        {
            if error {
                <FieldError key="error" id={noteId} message={error} />
            } else {
                <p key="hint" id={noteId} className="meta">{hint}</p>
            }
        }
    </div>;
}

impl FieldError(id: str, message: str) -> JsxElement {
    return <p id={id} className="flex items-center gap-1 text-meta text-destructive">
        <WarnIcon size={12} className="shrink-0" />
        {message}
    </p>;
}

impl SaveError(message: str) -> JsxElement {
    return <p role="alert" className="text-ui text-destructive">{message}</p>;
}
