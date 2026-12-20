impl AiSection -> JsxElement {
    has view: AiKeys | None = None,
        enabled: bool = False,
        ready: bool = False;

    async can with entry {
        await together([loadKeys(), loadSwitch()]);
        ready = True;
    }

    async def loadKeys {
        try {
            result = await (root spawn ListAiKeys());
            view = result.reports[0] if result.reports else None;
        } except Exception as e {
            toast.error("Could not load the AI settings");
        }
    }
    async def loadSwitch {
        try {
            result = await (root spawn GetAiSettings());
            settings: AiSettings | None = result.reports[0] if result.reports else None;
            if settings {
                enabled = settings.enabled;
            }
        } except Exception as e {
            toast.error("Could not load the AI settings");
        }
    }
    async def changed {
        forgetWorkspace();
        await together([loadKeys(), loadSwitch()]);
        w: any = window;
        w.dispatchEvent(new(w.CustomEvent, AI_CHANGED));
    }

    providers = view.providers if view is not None else [];
    return <section id="section-ai" aria-labelledby="section-title-ai" className="flex flex-col">
        <SectionHeader id="section-title-ai" title="AI" help={AI_HELP} />
        {
            if view is not None and not view.secrets_ready {
                <p
                    key="nosecrets"
                    data-setup-note="true"
                    className="surface mb-4 flex items-start gap-2 border-warning/60 bg-bg-elevated p-3 text-ui"
                ><WarnIcon size={16} className="mt-0.5 shrink-0 text-warning" />
                    This server cannot store keys yet. Ask whoever runs it to set FLOWLINE_SECRETS_KEY.
                </p>
            }
        }
        <div className="surface mb-4 bg-bg-elevated">
            <SettingRow
                label="AI agents"
                hint="Queue a run when a task lands on an agent's step. The chat works either way."
            >
                <AiSwitch
                    enabled={enabled}
                    loading={not ready}
                    describedBy="section-title-ai"
                    onChanged={changed}
                />
            </SettingRow>
            {
                if view is None {
                    <div key="wait" className="border-t px-4 py-3">
                        <Skeleton className="h-8 w-full" />
                    </div>
                }
            }
            {
                for p in providers {
                    <AiKeyRow
                        key={p.key + p.key_last}
                        provider={p}
                        secretsReady={view.secrets_ready}
                        onChanged={changed}
                    />
                }
            }
            {
                if view is not None {
                    <AiLimitRow
                        key={"limit" + str(view.daily_tokens)}
                        dailyTokens={view.daily_tokens}
                        tokensToday={view.tokens_today}
                        defaultModel={view.default_model}
                        onSaved={changed}
                    />
                }
            }
        </div>
        <div className="surface mb-4 bg-bg-elevated"><AiSentRow /></div>
        <div className="surface bg-bg-elevated">
            <SettingRow label="The agents and their runs are on the Agents page.">
                <Button asChild={True} variant="outline" size="sm">
                    <Link to="/ai"><AiMark />Open Agents</Link>
                </Button>
            </SettingRow>
        </div>
    </section>;
}
