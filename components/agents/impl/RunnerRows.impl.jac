impl RunnerRows(
    picked: str, keys: AiKeys | None, onPick: Callable[[str], any]
) -> JsxElement {
    def standing(runner: str) -> str {
        held = keyOf(keys, runner);
        if held is None {
            return "Needs a key";
        }
        return keyTrouble(keys, runner) or "Key ends in " + held.key_last;
    }

    return <fieldset className="shrink-0 divide-y border-y">
        <legend className="sr-only">Coding agent</legend>
        {
            for a in ACP_AGENTS {
                <label
                    key={a["key"]}
                    data-runner={a["key"]}
                    className={"flex min-h-16 cursor-pointer items-center gap-3 px-6 py-2 transition-colors duration-150 max-md:px-4 " + ("bg-bg-selected" if picked == a["key"] else "hover:bg-bg-hover")}
                >
                    <input
                        type="radio"
                        name="coding-agent"
                        value={a["key"]}
                        checked={picked == a["key"]}
                        className="size-4 shrink-0 accent-mark"
                        onChange={lambda { onPick(str(a["key"])) }}
                    />
                    <span className="min-w-0 flex-1">
                        <span className="block text-reading font-semibold">
                            {a["name"]}
                        </span>
                        <span className="block text-meta text-text-secondary">
                            {str(makerOf(str(a["key"]))["name"])
                                + " · "
                                + (
                                    "Asks before it acts"
                                        if a["asks"]
                                        else "Does not ask"
                                )}
                        </span>
                    </span>
                    <span className="num shrink-0 text-meta text-text-secondary">
                        {standing(str(a["key"]))}
                    </span>
                </label>
            }
        }
    </fieldset>;
}
