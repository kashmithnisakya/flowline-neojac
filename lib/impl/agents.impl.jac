impl agentsState(started: bool, keys: AiKeys, runsToday: int, dailyLimit: int) -> str {
    held = [p for p in keys.providers if p.connected];
    if not keys.sandbox_ready {
        return "no-host";
    }
    if len(held) == 0 {
        return "no-key" if keys.secrets_ready else "no-secrets";
    }
    if not started {
        return "ready";
    }
    if held[0].refused_at {
        return "refused";
    }
    if dailyLimit > 0 and runsToday >= dailyLimit {
        return "runs";
    }
    return "tokens" if keys.tokens_today >= keys.daily_tokens else "on";
}

impl nextDay -> str {
    d = new(Date);
    d.setUTCHours(24, 0, 0, 0);
    shown: any = d;
    return str(shown.toLocaleTimeString([], {"hour": "numeric", "minute": "2-digit"}));
}

impl agentsWords(state: str, maker: str, dailyLimit: int, dailyTokens: int) -> AgentsWords {
    if state == "no-host" {
        return AgentsWords(
            title="This server can't run agents yet",
            note="Whoever runs it has to set up a place for them to work first.",
            caption="They can't start on this server. " + READ_NOW,
        );
    }
    if state == "no-secrets" {
        return AgentsWords(
            title="This server can't keep a key yet",
            note="Ask whoever runs it to set FLOWLINE_SECRETS_KEY. Then add a key here.",
            caption="They wait for a key. " + READ_NOW,
        );
    }
    if state == "no-key" {
        return AgentsWords(
            title="Add a key and your agents start working",
            note="They run on Claude, on your own key. " + keyTerms(maker),
            caption="They wait for a key. " + READ_NOW,
        );
    }
    if state == "ready" {
        return AgentsWords(
            title="Your key is saved. Start your agents",
            note="They run on Claude, on your own key. " + keyTerms(maker),
            caption="They wait for you to start them. " + READ_NOW,
        );
    }
    if state == "refused" {
        return AgentsWords(
            title=maker + " refused this key",
            note="No agent can start until you replace it.",
            caption="Waiting for a working key.",
            act="Replace key",
        );
    }
    if state == "runs" {
        return AgentsWords(
            title="All " + str(dailyLimit) + " runs for today are used",
            note="Tasks that land now get no run. The agents start again at " + nextDay() + ".",
            caption="Paused until " + nextDay() + ".",
            act="Change key",
        );
    }
    if state == "tokens" {
        return AgentsWords(
            title="Today's " + countText(dailyTokens) + " tokens are used",
            note="Tasks that land now get no run. The agents start again at "
                + nextDay()
                + ", or when you raise the limit.",
            caption="Paused until " + nextDay() + ".",
            act="Change limit",
        );
    }
    return AgentsWords(
        title="Your agents run on Claude",
        note="Each one reads its task's repository and changes no file. To stop them, remove the "
            "key.",
        caption="Always on. An agent starts by itself when a task lands on its step.",
        act="Change key",
    );
}

impl keyTerms(maker: str) -> str {
    return maker + " bills you, and sees the task and the code an agent reads.";
}

impl modelShort(model: str) -> str {
    name = model.split(":")[-1] if model else "";
    family = "";
    digits: list[str] = [];
    for part in name.split("-") {
        if part in ["haiku", "sonnet", "opus", "fable"] {
            family = part[:1].upper() + part[1:];
        } elif len(part) > 0 and len(part) <= 2 {
            numeric = True;
            for c in part {
                if c not in "0123456789" {
                    numeric = False;
                }
            }
            if numeric {
                digits.append(part);
            }
        }
    }
    if family {
        return (family + " " + ".".join(digits)).strip();
    }
    return name or "No model";
}

impl modelOptions -> list[list[str]] {
    out: list[list[str]] = [];
    for p in AI_PROVIDERS {
        for m in p["models"] {
            out.append([p["key"] + ":" + m, modelShort(m)]);
        }
    }
    return out;
}

impl stepsOf(agent: AgentView, steps: list[StepView]) -> list[StepView] {
    return [s for s in steps if s.id in agent.steps];
}

impl countText(n: int) -> str {
    shown: any = n;
    return str(shown.toLocaleString("en-US"));
}

impl readSkill(file: any) -> str {
    if int(file.size) > MD_BYTES {
        return "";
    }
    said = str(await file.text());
    return said.replace("\r\n", "\n").strip();
}

impl downloadSkill(name: str, text: str) {
    w: any = window;
    doc: any = document;
    made: any = new(w.Blob, [text + "\n"], {"type": "text/markdown"});
    address = str(URL.createObjectURL(made));
    link: any = doc.createElement("a");
    link.href = address;
    link.download = "-".join(name.lower().split()) + ".md";
    link.click();
    w.setTimeout(lambda { URL.revokeObjectURL(address); }, 1000);
}

impl saveAgentEdits(id: str, changes: dict[str, any]) -> dict[str, any] {
    read = await (root spawn ListAgents());
    found = [a for a in (read.reports[0] if read.reports else []) if a.id == id];
    if len(found) == 0 {
        return {"ok": False, "message": "That agent is gone.", "agent": None};
    }
    held: AgentView = found[0];
    result = await (
        root spawn SaveAgent(
            agent_id=id,
            role_id=held.role_id,
            steps=held.steps,
            duties=held.duties,
            prompt=changes.get("prompt", held.prompt),
            model=changes.get("model", held.model),
            commands=held.commands,
            repo_id=held.repo_id,
        )
    );
    answer: any = result.reports[0] if result.reports else None;
    if answer and answer["ok"] {
        return {"ok": True, "message": "", "agent": decode[AgentView](answer["agent"])};
    }
    return {
        "ok": False,
        "message": answer["message"] if answer else "Could not save that agent",
        "agent": None,
    };
}
