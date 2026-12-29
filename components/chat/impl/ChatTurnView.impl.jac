impl foldSteps(moments: list[RunMoment]) -> list[list[RunMoment]] {
    out: list[list[RunMoment]] = [];
    for m in moments {
        last = out[len(out) - 1] if len(out) > 0 else [];
        if m.kind == "step" and len(last) > 0 and last[0].kind == "step" {
            last.append(m);
        } else {
            out.append([m]);
        }
    }
    return out;
}

impl stepsLabel(count: int) -> str {
    return "1 step" if count == 1 else str(count) + " steps";
}

impl ChatTurnView(turn: ChatTurn, live: bool) -> JsxElement {
    groups = foldSteps(turn.moments);
    return <li data-chat-turn={str(turn.ask.n)} className="grid gap-3">
        <p
            data-chat-ask="true"
            className="max-w-[85%] justify-self-end rounded-lg bg-muted px-3 py-2 break-words whitespace-pre-wrap"
        >{turn.ask.text}</p>
        <ol className="grid grid-cols-1 gap-3" hidden={len(groups) == 0}>
            {
                for g in groups {
                    if g[0].kind == "step" {
                        <li key={g[0].key} data-chat-steps={str(len(g))}>
                            <details className="text-meta">
                                <summary
                                    className="w-fit cursor-pointer text-text-tertiary hover:text-text-primary"
                                >{stepsLabel(len(g))}</summary>
                                <ol className="mt-2 grid grid-cols-1 gap-2">
                                    {
                                        for m in g {
                                            <RunStep
                                                key={m.key}
                                                moment={m}
                                                live={live}
                                            />
                                        }
                                    }
                                </ol>
                            </details>
                        </li>
                    } else {
                        <RunStep key={g[0].key} moment={g[0]} live={live} />
                    }
                }
            }
        </ol>
        {
            if turn.end {
                <p
                    key="end"
                    data-chat-end="true"
                    className="text-meta text-text-tertiary"
                >{turn.end}</p>
            }
        }
    </li>;
}
