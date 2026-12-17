impl codes(draft: dict[str, any]) -> bool {
    for t in AGENT_TOOLS {
        if "needs" in t and t["key"] in draft["tools"] {
            return True;
        }
    }
    for d in AGENT_DUTIES {
        if "needs" in d and d["key"] in draft["duties"] {
            return True;
        }
    }
    return False;
}

impl dialogSteps(draft: dict[str, any]) -> list[str] {
    if codes(draft) {
        return ["Role", "When", "Tools", "Runs on", "Prompt", "Model"];
    }
    return ["Role", "When", "Tools", "Prompt", "Model"];
}

impl stepRefused(draft: dict[str, any], error: str) -> int {
    if error in REFUSED_AT {
        for (i, name) in enumerate(dialogSteps(draft)) {
            if name == REFUSED_AT[error] {
                return i;
            }
        }
    }
    return -1;
}

impl providerOf(runner: str) -> str {
    for row in ACP_AGENTS {
        if row["key"] == runner {
            return row["provider"];
        }
    }
    return "";
}

impl keyFor(runner: str) -> str {
    wanted = providerOf(runner);
    for p in AI_PROVIDERS {
        if p["key"] == wanted {
            return p["name"];
        }
    }
    return "";
}

impl modelsFor(draft: dict[str, any], models: list[list[str]]) -> list[list[str]] {
    provider = providerOf(draft["runner"]);
    if not codes(draft) or provider == "" {
        return models;
    }
    return [m for m in models if m[0].startswith(provider + ":")];
}

impl settleCoding(
    before: dict[str, any], draft: dict[str, any], defaultModel: str
) -> dict[str, any] {
    out = {**draft};
    if not codes(draft) {
        if codes(before) and out["model"] == "" {
            out["model"] = defaultModel;
        }
        return out;
    }
    if out["runner"] == "" and len(ACP_AGENTS) == 1 {
        out["runner"] = ACP_AGENTS[0]["key"];
    }
    mine = providerOf(out["runner"]) + ":";
    if mine != ":" and out["model"] != "" and not out["model"].startswith(mine) {
        out["model"] = defaultModel if defaultModel.startswith(mine) else "";
    }
    return out;
}
