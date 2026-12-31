impl AgentSettings(
    keys: AiKeys | None,
    runner: str,
    agents: list[AgentView],
    started: bool,
    items: list[ReadyItem],
    openKey: str,
    onChanged: Callable[[], any],
    onChoose: Callable[[], any],
    onAct: Callable[[str], any],
) -> JsxElement {
    providers = keys.providers if keys is not None else [];
    onIt = len([a for a in agents if a.runner == runner]);
    model = modelOfAll(agents, runner);
    return <div
        data-agent-settings="true"
        className="grid items-start gap-8 lg:grid-cols-[minmax(0,1fr)_minmax(0,26rem)]"
    >
        <div className="flex min-w-0 flex-col gap-6">
            <SettingsGroup title="Coding agent" group="agent">
                <SettingRow
                    label={codingAgent(runner) + (" · " + model if model else "")}
                    hint={whoRuns(onIt, len(agents)) + "Change it for one role from that role's skill file."}
                >
                    <Button
                        variant="outline"
                        size="sm"
                        onClick={onChoose}
                    >Change</Button>
                </SettingRow>
            </SettingsGroup>
            {
                if keys is not None and not keys.secrets_ready {
                    <p
                        key="nosecrets"
                        data-setup-note="true"
                        className="surface flex items-start gap-2 border-warning/60 p-3 text-ui"
                    ><WarnIcon size={16} className="mt-0.5 shrink-0 text-warning" />
                        This server cannot store keys yet. Ask whoever runs it to set FLOWLINE_SECRETS_KEY.
                    </p>
                }
            }
            <SettingsGroup title="Keys and limits" group="keys">
                {
                    for p in providers {
                        <AiKeyRow
                            key={p.key + p.key_last + ("-open" if openKey == p.key else "")}
                            provider={p}
                            others={sum([q.roles for q in providers if q.key != p.key])}
                            main={p.key == makerOf(runner)["key"]}
                            secretsReady={keys.secrets_ready}
                            sandbox={keys.sandbox_ready}
                            started={started}
                            opened={openKey == p.key}
                            onChanged={onChanged}
                        />
                    }
                }
                {
                    if keys is not None {
                        <AiLimitRow
                            key={"limit" + str(keys.daily_tokens)}
                            dailyTokens={keys.daily_tokens}
                            tokensToday={keys.tokens_today}
                            defaultModel={keys.default_model}
                            onSaved={onChanged}
                        />
                    }
                }
            </SettingsGroup>
            <div className="surface"><AiSentRow /></div>
        </div>
        <ReadyList
            items={items}
            elsewhere="on each project's Settings tab"
            loading={keys is None}
            onAct={onAct}
        />
    </div>;
}
