impl stepWord(status: str, live: bool, asking: bool) -> str {
    if status == "completed" {
        return "";
    }
    if status == "failed" {
        return "Failed";
    }
    if asking {
        return "Asking";
    }
    return "Running" if live else "Not finished";
}

impl RunStep(moment: RunMoment, live: bool, asking: bool = False) -> JsxElement {
    row = moment.row;
    if moment.kind == "message" {
        return <li data-moment="message">
            <Markdown text={moment.text} className="overflow-x-auto" />
        </li>;
    }
    if moment.kind == "attempt" {
        return <li
            data-moment="attempt"
            className="border-t pt-2 text-meta font-medium text-text-secondary"
        >{"Attempt " + str(row.attempt)}</li>;
    }
    if moment.kind != "step" {
        return <li
            data-moment={moment.kind}
            className="break-words text-meta text-text-tertiary"
        >{row.title or row.body}</li>;
    }
    word = "" if row.body else stepWord(row.status, live, asking);
    title = row.title or row.path or "A step with no name";
    return <li
        data-moment="step"
        data-step-status={row.status}
        className="grid grid-cols-[14px_minmax(0,1fr)_auto] items-center gap-x-2 leading-[18px]"
    >
        <ToolGlyph tool={row.tool} />
        <span
            title={title}
            className={"truncate text-text-secondary" + (" font-mono text-meta" if row.tool == "execute" else "")}
        >{title}</span>
        <span className="text-meta text-text-tertiary">
            {
                if word {
                    <span key="word">{word}</span>
                } else {
                    <span key="done" className="sr-only">
                        {"" if row.body else "Done"}
                    </span>
                }
            }
        </span>
        {
            if row.body {
                <span
                    key="why"
                    className="col-span-2 col-start-2 break-words text-meta text-text-tertiary"
                >{row.body}</span>
            }
        }
    </li>;
}
