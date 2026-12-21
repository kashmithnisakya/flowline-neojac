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
