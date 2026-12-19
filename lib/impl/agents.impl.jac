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

impl offeredTools(held: list[str], sandbox: bool) -> list[dict[str, str]] {
    return [t for t in AGENT_TOOLS if sandbox or "needs" not in t or t["key"] in held];
}

impl toolKind(key: str) -> str {
    for t in AGENT_TOOLS {
        if t["key"] == key {
            return t["kind"];
        }
    }
    return "";
}

impl covers(access: dict[str, bool], kind: str) -> bool {
    if kind == "read" {
        return True;
    }
    return kind in access and bool(access[kind]);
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

impl modelLabel(model: str, models: list[list[str]]) -> str {
    if not model {
        return "No model chosen";
    }
    for m in models {
        if m[0] == model {
            return m[1];
        }
    }
    return model.replace(":", " / ");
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
    for word in ["haiku", "sonnet", "opus"] {
        if word in model {
            return word;
        }
    }
    return model.split(":")[-1] if model else "No model";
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

impl nodeId -> str {
    return "n" + str(Math.floor(Math.random() * 100000000));
}

impl startCanvas(a: AgentView) -> dict[str, any] {
    nodes: list[dict[str, any]] = [];
    edges: list[dict[str, str]] = [];
    last = "";
    x = 30;
    reads: list[str] = [];
    acts: list[str] = [];
    for t in a.tools {
        if toolKind(t) == "read" {
            reads.append(t);
        } else {
            acts.append(t);
        }
    }
    plan: list[dict[str, any]] = [{"type": "trigger", "cfg": {}}];
    for t in reads {
        plan.append({"type": "tool", "cfg": {"tool": t}});
    }
    plan.append({"type": "prompt", "cfg": {"text": a.prompt}});
    if a.mode == "suggest" and len(acts) > 0 {
        plan.append({"type": "approval", "cfg": {"who": a.role_id}});
    }
    for t in acts {
        plan.append({"type": "tool", "cfg": {"tool": t}});
    }
    for p in plan {
        nid = nodeId();
        nodes.append({"id": nid, "type": p["type"], "x": x, "y": 70, "cfg": p["cfg"]});
        if last {
            edges.append({"id": nodeId(), "from": last, "to": nid});
        }
        last = nid;
        x = x + 230;
    }
    return {"nodes": nodes, "edges": edges};
}
