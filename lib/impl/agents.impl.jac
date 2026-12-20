impl draftOf(a: AgentView) -> dict[str, any] {
    return {
        "id": a.id,
        "name": a.name,
        "role_id": a.role_id,
        "projects": a.projects,
        "steps": a.steps,
        "event": a.event,
        "tools": [t for t in a.tools if toolKind(t) != ""],
        "access": {"suggest": bool(a.access["suggest"]), "write": bool(a.access["write"])},
        "mode": a.mode,
        "duties": list(a.duties),
        "prompt": a.prompt,
        "rules": a.rules,
        "model": a.model,
        "runner": a.runner,
        "commands": a.commands,
        "repo_id": a.repo_id,
    };
}

impl toolKind(key: str) -> str {
    for t in AGENT_TOOLS {
        if t["key"] == key {
            return t["kind"];
        }
    }
    return "";
}

impl eventWord(key: str) -> str {
    for e in AGENT_EVENTS {
        if e[0] == key {
            return e[1];
        }
    }
    return "";
}

impl stepName(steps: list[StepView], sid: str) -> str {
    for s in steps {
        if s.id == sid {
            return s.name;
        }
    }
    return "";
}

impl whenText(event: str, stepIds: list[str], steps: list[StepView]) -> str {
    if event {
        return eventWord(event);
    }
    names: list[str] = [];
    for sid in stepIds {
        n = stepName(steps, sid);
        if n {
            names.append(n);
        }
    }
    return ("Lands on " + ", ".join(names)) if len(names) > 0 else "No trigger yet";
}

impl modelReady(model: str, models: list[list[str]]) -> bool {
    for m in models {
        if m[0] == model {
            return True;
        }
    }
    return False;
}

impl statusOf(a: AgentView, models: list[list[str]], sandbox: bool) -> list[str] {
    if not a.model {
        return ["Needs a model", "warn"];
    }
    if not modelReady(a.model, models) {
        return ["Needs an API key", "warn"];
    }
    if a.enabled and not a.runs {
        return ["On, does not run", "muted"];
    }
    if a.enabled and a.runner and not sandbox {
        return ["Cannot run here", "muted"];
    }
    return ["On", "ok"] if a.enabled else ["Off", "muted"];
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

impl stepsText(stepIds: list[str], steps: list[StepView]) -> str {
    names: list[str] = [];
    for s in steps {
        if s.id in stepIds {
            names.append(s.name);
        }
    }
    return ", ".join(names) if len(names) > 0 else "No step";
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

impl editsOver(fresh: AgentView, base: dict[str, any], draft: dict[str, any]) -> dict[str, any] {
    out = draftOf(fresh);
    for key in AGENT_EDITS {
        was = "\n".join(base[key]) if key == "commands" else str(base[key]);
        now = "\n".join(draft[key]) if key == "commands" else str(draft[key]);
        if now != was {
            out[key] = draft[key];
        }
    }
    return out;
}

impl saveAgentEdits(id: str, base: dict[str, any], draft: dict[str, any]) -> dict[str, any] {
    read = await (root spawn ListAgents());
    fresh: AgentView | None = None;
    for a in (read.reports[0] if read.reports else []) {
        if a.id == id {
            fresh = a;
        }
    }
    if fresh is None {
        return {"ok": False, "message": "That agent is gone.", "agent": None};
    }
    sent = editsOver(fresh, base, draft);
    result = await (
        root spawn SaveAgent(
            agent_id=id,
            role_id=sent["role_id"],
            steps=sent["steps"],
            duties=sent["duties"],
            prompt=sent["prompt"],
            rules=sent["rules"],
            model=sent["model"],
            commands=sent["commands"],
            repo_id=sent["repo_id"],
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
