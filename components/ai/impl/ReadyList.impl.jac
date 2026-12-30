impl ReadyList(
    items: list[ReadyItem],
    elsewhere: str,
    onAct: Callable[[str], any],
    loading: bool = False,
) -> JsxElement {
    done = len([i for i in items if i.done]);
    return <div className="flex flex-col gap-2" aria-busy={loading}>
        <SettingsGroup title="Ready for agents" group="ready">
            <ul data-ready={str(done) + "/" + str(len(items))}>
                {
                    for i in items {
                        <li
                            key={i.key}
                            data-ready-item={i.key}
                            data-done={"true" if i.done else "false"}
                            className="flex min-h-12 items-center gap-3 px-4 py-2 not-first:border-t"
                        >
                            <Tick done={i.done} />
                            <div className="min-w-0 flex-1">
                                <div className="text-ui font-medium">{i.label}</div>
                                {
                                    if i.note {
                                        <p key="note" className="meta">{i.note}</p>
                                    }
                                }
                            </div>
                            {
                                if i.done or not i.act {
                                    <span
                                        key="value"
                                        className="num min-w-0 truncate text-meta text-text-secondary"
                                    >{i.value}</span>
                                } else {
                                    <Button
                                        key="act"
                                        variant="outline"
                                        size="sm"
                                        onClick={lambda { launch(onAct(i.key)); }}
                                    >{i.act}</Button>
                                }
                            }
                        </li>
                    }
                }
            </ul>
        </SettingsGroup>
        {
            if len(items) > 0 {
                <p key="foot" className="meta">
                    {str(done)
                        + " of "
                        + str(len(items))
                        + ". Shown here and "
                        + elsewhere
                        + "."}
                </p>
            }
        }
    </div>;
}
