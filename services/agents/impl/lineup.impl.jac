impl agents_for_roles(holder: Root) -> list[Agent] {
    out: list[Agent] = [];
    for box in [holder --> [?:Agents]] {
        out.extend([a for a in [box --> [?:Agent]] if a.for_role]);
    }
    return out;
}

impl main_runner(holder: Root) -> str {
    held = [a.runner for a in agents_for_roles(holder)];
    best = str(ACP_AGENTS[0]["key"]);
    for row in ACP_AGENTS {
        if held.count(row["key"]) > held.count(best) {
            best = row["key"];
        }
    }
    return best;
}

impl run_on(agents: list[Agent], runner: str, model: str) {
    for a in agents {
        a.runner = runner;
        a.model = model;
        a.updated_at = now_iso();
    }
}

impl acp_agent(key: str) -> dict[str, any] {
    for row in ACP_AGENTS {
        if row["key"] == key {
            return row;
        }
    }
    return {};
}

impl provider_info(key: str) -> dict[str, any] {
    for item in AI_PROVIDERS {
        if item["key"] == key {
            return item;
        }
    }
    return {};
}

impl model_base(provider: str) -> str {
    asked = os.environ.get("FLOWLINE_" + provider.upper() + "_BASE", "").strip().rstrip(
        "/"
    );
    return asked or str(provider_info(provider).get("base") or "");
}
