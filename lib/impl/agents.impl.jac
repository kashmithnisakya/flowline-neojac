impl makerOf(runner: str) -> dict[str, any] {
    for a in ACP_AGENTS {
        for p in AI_PROVIDERS {
            if a["key"] == runner and a["provider"] == p["key"] {
                return p;
            }
        }
    }
    return AI_PROVIDERS[0];
}

impl keyOf(keys: AiKeys | None, runner: str) -> ProviderView | None {
    held = [
        p
        for p in (keys.providers if keys is not None else [])
        if p.key == makerOf(runner)["key"] and p.connected
    ];
    return held[0] if len(held) > 0 else None;
}

impl keyTrouble(keys: AiKeys | None, runner: str) -> str {
    held = keyOf(keys, runner);
    maker = str(makerOf(runner)["name"]);
    if held is None {
        return "No " + maker + " key" if keys is not None else "";
    }
    return maker + " refused its key" if held.refused_at else "";
}

impl agentsState(
    started: bool, runner: str, keys: AiKeys, runsToday: int, dailyLimit: int
) -> str {
    held = keyOf(keys, runner);
    if not keys.sandbox_ready {
        return "no-host";
    }
    if held is None {
        return "no-key" if keys.secrets_ready else "no-secrets";
    }
    if not started {
        return "ready";
    }
    if held.refused_at {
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

impl agentsWords(
    state: str, runner: str, onIt: int, total: int, dailyLimit: int, dailyTokens: int
) -> AgentsWords {
    maker = str(makerOf(runner)["name"]);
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
            note="Pick the coding agent they run on. It uses your own key. "
                + keyTerms(maker)
                + " "
                + editTerms(runner),
            caption="They wait for a key. " + READ_NOW,
        );
    }
    if state == "ready" {
        return AgentsWords(
            title="Your key is saved. Start your agents",
            note="Pick the coding agent they run on. It uses your own key. "
                + keyTerms(maker)
                + " "
                + editTerms(runner),
            caption="They wait for you to start them. " + READ_NOW,
        );
    }
    if state == "refused" {
        return AgentsWords(
            title=maker + " refused this key",
            note=(
                "The roles on " + codingAgent(runner) + " can't"
                    if 0 < onIt and onIt < total
                    else "No agent can"
            )
                + " start until you replace it.",
            caption="Waiting for a working key.",
            act="Replace key",
        );
    }
    if state == "paused" {
        return AgentsWords(
            title="Your agents are paused",
            note="No run starts until you resume. A task that lands now waits in the "
                "queue, and a run already going finishes.",
            caption="Paused. Runs wait until you resume.",
            act="Resume",
        );
    }
    if state == "runs" {
        return AgentsWords(
            title="All " + str(dailyLimit) + " runs for today are used",
            note="Tasks that land now get no run. The agents start again at "
                + nextDay()
                + ".",
            caption="Paused until " + nextDay() + ".",
            act="Change agent",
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
        title="Your agents run on " + codingAgent(runner),
        note=whoRuns(onIt, total)
            + "On Building an agent changes files and opens a pull request once you "
                "say yes. "
            + "On the other steps it reads the code and cannot change it. Pause all "
                "agents stops them starting.",
        caption="Always on. An agent starts by itself when a task lands on its step.",
        act="Change agent",
    );
}

impl keyTerms(maker: str) -> str {
    return maker
        + " bills you, and sees the task, the code an agent reads and the changes it "
            "makes.";
}

impl editTerms(runner: str) -> str {
    if asksFirst(runner) {
        return "On Building it changes files and runs commands, and asks you on the "
            "task before "
            + "anything that does more than read.";
    }
    return "On Building it changes files and runs commands without asking. You see the "
        "whole "
        + "change before it is pushed.";
}

impl chatNote(keys: AiKeys | None, runner: str) -> str {
    maker = str(makerOf(CHAT_AGENT)["name"]);
    if makerOf(runner)["name"] == maker {
        return "";
    }
    said = "The chat stays on " + codingAgent(CHAT_AGENT);
    if keyOf(keys, CHAT_AGENT) is None {
        return said + " and needs an " + maker + " key of its own.";
    }
    return said + ", on your " + maker + " key.";
}

impl countWord(n: int) -> str {
    words = [
        "no",
        "one",
        "two",
        "three",
        "four",
        "five",
        "six",
        "seven",
        "eight",
        "nine",
    ];
    return words[n] if n < len(words) else str(n);
}

impl whoRuns(onIt: int, total: int) -> str {
    if total == 0 {
        return "";
    }
    if onIt < total {
        rest = "The other has an agent of its own. "
            if total - onIt == 1
            else "The others have an agent of their own. ";
        return str(onIt) + " of " + str(total) + " roles use it. " + rest;
    }
    return "All " + countWord(total) + " roles use it. " if total > 1 else "";
}

impl willRun(runner: str, role: str, total: int) -> str {
    name = codingAgent(runner);
    if role {
        return "The "
            + role
            + " will run on "
            + name
            + ". Its skill file stays as it is.";
    }
    many = "All " + countWord(total) + " roles" if total > 1 else "Your one role";
    return many + " will run on " + name + ". Your skill files stay as they are.";
}

impl modelShort(model: str) -> str {
    name = model.split(":")[-1] if model else "";
    if not name {
        return "Its default model" if model else "No model";
    }
    parts = name.split("-");
    if parts[0] == "gpt" {
        rest = [p[:1].upper() + p[1:] for p in parts[2:]];
        return " ".join(["GPT-" + (parts[1] if len(parts) > 1 else "")] + rest);
    }
    family = "";
    digits: list[str] = [];
    for part in parts {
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
    return (family + " " + ".".join(digits)).strip() if family else name;
}

impl modelOptions(runner: str) -> list[list[str]] {
    maker = makerOf(runner);
    out: list[list[str]] = [];
    for m in maker["models"] {
        value = str(maker["key"]) + ":" + str(m);
        out.append([value, modelShort(value)]);
    }
    return out;
}

impl modelOfAll(agents: list[AgentView], runner: str) -> str {
    held = [a.model for a in agents if a.runner == runner];
    if len(held) == 0 {
        return "";
    }
    for m in held {
        if m != held[0] {
            return "Set by role";
        }
    }
    return "Its default" if held[0].endswith(":") else modelShort(held[0]);
}

impl runsOn(runner: str, model: str) -> str {
    said = modelShort(model);
    return codingAgent(runner)
        + ", "
        + ("its default model" if model.endswith(":") else said);
}

impl stepsOf(agent: AgentView, steps: list[StepView]) -> list[StepView] {
    return [s for s in steps if s.id in agent.steps];
}

impl editPlaces(agent: AgentView, steps: list[StepView]) -> list[str] {
    places: list[str] = [];
    if "edit_repo" not in agent.tools {
        return places;
    }
    gated = [s.id for s in steps if s.needs_pr];
    merged: list[str] = [];
    for s in steps {
        for i in range(len(s.next_ids)) {
            if i < len(s.next_triggers) and s.next_triggers[i] == "pr_merged" {
                merged.append(s.next_ids[i]);
            }
        }
    }
    for s in stepsOf(agent, steps) {
        opens = False;
        for to in s.next_ids {
            if to in gated {
                opens = True;
            }
        }
        if opens and s.id in merged {
            places.append(s.name + "'s one cleanup" + ON_ITS_OWN);
        } elif opens {
            places.append(s.name);
        }
    }
    return places;
}

impl placesText(places: list[str]) -> str {
    if len(places) < 2 {
        return "".join(places);
    }
    return ", ".join(places[:-1]) + " and " + places[-1];
}

impl answeredOn(places: list[str]) -> bool {
    for p in places {
        if not p.endswith(ON_ITS_OWN) {
            return True;
        }
    }
    return False;
}

impl commandLines(text: str) -> list[str] {
    kept: list[str] = [];
    for line in text.split("\n") {
        said = line.strip();
        if said and said not in kept {
            kept.append(said);
        }
    }
    return kept;
}

impl commandsProblem(lines: list[str]) -> str {
    most = AGENT_SETUP["commands"];
    if len(lines) > most {
        return "Keep it to " + str(most) + " commands.";
    }
    for line in lines {
        if len(line) > AGENT_SETUP["command"] {
            return "A command is one line of up to "
                + str(AGENT_SETUP["command"])
                + " characters.";
        }
        for mark in COMMAND_JOINS {
            if mark in line {
                return COMMAND_JOINED;
            }
        }
    }
    return "";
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
            runner=held.runner,
            model=changes.get("model", held.model),
            commands=changes.get("commands", held.commands),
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

impl askedAgent -> str {
    w: any = window;
    params: any = new(w.URLSearchParams, str(w.location.search));
    return str(params.get("agent") or "");
}
