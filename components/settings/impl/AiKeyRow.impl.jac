impl AiKeyRow(
    provider: ProviderView,
    secretsReady: bool,
    sandbox: bool,
    started: bool,
    onChanged: Callable[[], any],
) -> JsxElement {
    has changing: bool = False,
        busy: bool = False;

    saved = provider.connected;
    starts = not saved and sandbox;

    async def run(what: str, key: str) {
        busy = True;
        try {
            result: any = None;
            if what == "save" and starts {
                result = await (root spawn StartAgents(provider=provider.key, api_key=key));
            } elif what == "save" {
                result = await (root spawn SaveProviderKey(provider=provider.key, api_key=key));
            } elif what == "test" {
                result = await (root spawn TestProvider(provider=provider.key));
            } else {
                result = await (root spawn RemoveProviderKey(provider=provider.key));
            }
            answer: any = result.reports[0] if result.reports else None;
            if what == "remove" {
                toast.success(
                    "Key removed. Your agents have stopped." if started else "Key removed"
                );
            } elif answer and answer["ok"] {
                toast.success(
                    "The provider answered"
                        if what == "test"
                        else (
                            "Your agents have started"
                                if starts
                                else "Key saved. It will not be shown again."
                        ),
                );
                if what == "save" {
                    await (root spawn TestProvider(provider=provider.key));
                }
            } else {
                toast.error(answer["message"] if answer else "Could not reach the provider");
            }
            await onChanged();
        } except Exception as e {
            toast.error("Could not change the key");
        }
        busy = False;
    }

    hint = "Sealed when saved, never shown again.";
    if starts {
        hint = "Adding one starts your agents. " + hint;
    } elif saved and started {
        hint = "Remove it to stop your agents. " + hint;
    } elif saved and sandbox {
        hint = "Your agents have not started. Start them on the Agents page.";
    }
    return <div className="not-first:border-t" data-key-row={provider.key}>
        <SettingRow label={provider.name + " key"} hint={hint}>
            <div className="flex items-center gap-3">
                <span
                    className={"num text-ui " + ("text-text-secondary" if saved else "text-text-tertiary")}
                >{("•••• " + provider.key_last) if saved else "No key"}</span>
                {
                    if saved and provider.refused_at {
                        <span
                            key="refused"
                            data-key-refused="true"
                            className="ai-chip ai-chip-settled border-warning/60!"
                        >{"Refused by " + provider.name}</span>
                    }
                }
                <Button
                    variant="outline"
                    size="sm"
                    aria-expanded={changing}
                    onClick={lambda { changing = not changing; }}
                >{("Change" if saved else "Add key") if not changing else "Close"}</Button>
            </div>
        </SettingRow>
        {
            if changing {
                <div key="change" className="flex flex-col gap-3 border-t px-4 py-3">
                    <p className="text-meta text-pretty text-text-secondary">
                        {keyTerms(provider.name)}
                    </p>
                    <KeyField
                        provider={provider.key}
                        label={provider.name + " API key"}
                        act={"Start agents" if starts else "Save key"}
                        secretsReady={secretsReady}
                        busy={busy}
                        onSave={lambda (k: str) { run("save", k) }}
                    />
                    {
                        if saved {
                            <div key="acts" className="flex flex-wrap gap-2">
                                <Button
                                    variant="outline"
                                    size="sm"
                                    disabled={busy}
                                    onClick={lambda { launch(run("test", "")); }}
                                >Test connection</Button>
                                <Button
                                    variant="ghost"
                                    size="sm"
                                    className="text-destructive"
                                    disabled={busy}
                                    onClick={lambda { launch(run("remove", "")); }}
                                >Remove key</Button>
                            </div>
                        }
                    }
                </div>
            }
        }
    </div>;
}
