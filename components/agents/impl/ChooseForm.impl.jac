impl ChooseForm(
    runner: str,
    model: str,
    role: str,
    total: int,
    keys: AiKeys | None,
    busy: bool,
    refused: str,
    onUse: Callable[[dict[str, any]], any],
    onKey: Callable[[str], any],
    onCancel: Callable[[], any],
) -> JsxElement {
    has picked: str = runner,
        chosen: str = model,
        apiKey: str = "",
        only: bool = role != "";

    maker = str(makerOf(picked)["name"]);
    held = keyOf(keys, picked);
    asks = held is None or bool(held.refused_at);
    lacking = asks and not apiKey.strip();
    chat = chatNote(keys, picked);

    def pick(key: str) {
        picked = key;
        chosen = model if key == runner else str(modelOptions(key)[0][0]);
        apiKey = "";
    }
    def use(e: any) {
        e.preventDefault();
        if lacking {
            document.getElementById("choose-key").focus();
        } elif not busy {
            onUse({
                "runner": picked,
                "model": chosen,
                "api_key": apiKey.strip(),
                "only": only,
            });
        }
    }

    return <form className="flex flex-col" onSubmit={use}>
        <RunnerRows picked={picked} keys={keys} onPick={pick} />
        <div className="flex flex-col gap-4 px-6 py-4 max-md:px-4">
            <ChooseKey
                key={"key-" + picked}
                maker={maker}
                asks={asks}
                apiKey={apiKey}
                onType={lambda (v: str) { apiKey = v; }}
                onKey={lambda { onKey(picked) }}
            />
            <div className="flex flex-wrap gap-x-6 gap-y-4">
                <div className="grid w-44 gap-2">
                    <Label htmlFor="choose-model">Model</Label>
                    <PickMenu
                        id="choose-model"
                        value={chosen}
                        options={modelOptions(picked)}
                        onPick={lambda (value: str) { chosen = value; }}
                    />
                </div>
                {
                    if role and total > 1 {
                        <ScopePick
                            key="scope"
                            only={only}
                            total={total}
                            onOnly={lambda (v: bool) { only = v; }}
                        />
                    }
                }
            </div>
            <p
                data-choose-says="true"
                aria-live="polite"
                className="text-ui text-pretty"
            >
                {willRun(picked, role if only else "", total)
                    + (" " + chat if chat else "")}
            </p>
            {
                if refused {
                    <div key="refused" role="alert">
                        <ErrorNote message={refused} />
                    </div>
                }
            }
        </div>
        <ChooseFoot
            label={"Saving…" if busy else "Use " + codingAgent(picked)}
            off={lacking or busy}
            onCancel={onCancel}
        />
    </form>;
}
