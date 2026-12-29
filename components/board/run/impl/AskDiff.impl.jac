impl diffLines(body: str) -> list[DiffLine] {
    out: list[DiffLine] = [];
    file = "";
    for line in body.rstrip("\n").split("\n") {
        if line.startswith("--- ") or line.startswith("+++ ") {
            if line[4:] != file {
                file = line[4:];
                out.append(DiffLine(n=len(out), sign="", text=file, kind="file"));
            }
        } elif line.startswith("-") or line.startswith("+") {
            out.append(
                DiffLine(
                    n=len(out),
                    sign=line[:1],
                    text=line[1:],
                    kind="del" if line.startswith("-") else "add",
                ),
            );
        } else {
            out.append(DiffLine(n=len(out), sign="", text=line, kind="same"));
        }
    }
    return out;
}

impl AskDiff(body: str) -> JsxElement {
    diff = body.startswith("--- ");
    return <div
        tabIndex={0}
        role="region"
        aria-label={"The change" if diff else "The command"}
        hidden={not body}
        className="max-h-64 overflow-auto rounded-md bg-muted p-2 font-mono text-meta"
    >
        {
            if diff {
                <div key="diff" className="grid grid-cols-1">
                    {
                        for line in diffLines(body) {
                            if line.kind == "file" {
                                <p
                                    key={line.n}
                                    data-diff="file"
                                    className="break-all font-semibold text-text-secondary"
                                >{line.text}</p>
                            } else {
                                <p
                                    key={line.n}
                                    data-diff={line.kind}
                                    className={"grid grid-cols-[12px_minmax(0,1fr)] gap-x-2 " + ("text-text-secondary" if line.kind == "del" else "text-text-primary")}
                                >
                                    <span>{line.sign}</span>
                                    <span className="whitespace-pre-wrap break-all">
                                        {line.text}
                                    </span>
                                </p>
                            }
                        }
                    }
                </div>
            } else {
                <pre key="command" className="whitespace-pre-wrap break-all font-mono">
                    {body}
                </pre>
            }
        }
    </div>;
}
