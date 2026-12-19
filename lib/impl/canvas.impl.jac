impl layoutOf(c: Canvas) -> list[dict[str, any]] {
    out: list[dict[str, any]] = [];
    for key in AGENT_CANVAS_NODES {
        spot = NODE_SPOTS[key];
        x = float(spot[0]);
        y = float(spot[1]);
        for n in c.nodes {
            if n.id == key {
                x = float(n.x);
                y = float(n.y);
            }
        }
        out.append({"id": key, "x": x, "y": y});
    }
    return out;
}

impl positionsOf(nodes: list[dict[str, any]]) -> Canvas {
    return Canvas(
        nodes=[
            CanvasNode(id=str(n["id"]), kind=str(n["id"]), x=int(n["x"]), y=int(n["y"]), cfg={})
            for n in nodes
        ],
        edges=[],
    );
}

impl findNode(nodes: list[dict[str, any]], id: str) -> dict[str, any] {
    for n in nodes {
        if n["id"] == id {
            return n;
        }
    }
    return {};
}

impl roleName(roles: list[RoleView], id: str) -> str {
    for r in roles {
        if r.id == id {
            return r.name;
        }
    }
    return "its role";
}

impl nodeText(
    key: str, a: AgentView, draft: dict[str, any], steps: list[StepView], repos: list[RepoView]
) -> str {
    if key == "when" {
        return whenText(a.event, a.steps, steps);
    }
    if key == "brief" {
        line = str(draft["prompt"]).strip().split("\n")[0];
        return (line[:60] + "…") if len(line) > 60 else (line or "No brief yet");
    }
    if key == "agent" {
        return codingAgent(a.runner or "claude") + " · " + modelShort(str(draft["model"]));
    }
    if key == "allowed" {
        where = "The task's repository";
        for r in repos {
            if r.id == draft["repo_id"] {
                where = r.full_name;
            }
        }
        cmds: list[str] = [c for c in draft["commands"] if c.strip()];
        more = (" +" + str(len(cmds) - 1)) if len(cmds) > 1 else "";
        return where + ((" · " + cmds[0] + more) if len(cmds) > 0 else "");
    }
    if key == "ask" {
        return "Refused for now";
    }
    return "A summary of the run";
}

impl fixedLines(key: str, a: AgentView, steps: list[StepView], roles: list[RoleView]) -> list[str] {
    if key == "when" {
        return [
            whenText(a.event, a.steps, steps),
            "The steps "
                + roleName(roles, a.role_id)
                + " owns on the flow line. Flowline sets them, so the canvas shows them and does "
                    "not change them.",
        ];
    }
    if key == "ask" {
        return [
            "Refused for now.",
            "The agent may not ask to edit a file or run a command: every ask is refused, so a run "
            "reads the repository and reports. Asks that come to you to allow or deny come later.",
        ];
    }
    return [
        "A summary on the task's sheet.",
        "What the run read and what it would change. A pull request comes later.",
    ];
}

impl edgePath(f: dict[str, any], t: dict[str, any]) -> str {
    fx = float(f["x"]);
    fy = float(f["y"]);
    tx = float(t["x"]);
    ty = float(t["y"]);
    if abs(tx - fx) >= abs(ty - fy) {
        ahead = tx >= fx;
        x1 = fx + NODE_W if ahead else fx;
        x2 = tx if ahead else tx + NODE_W;
        y1 = fy + NODE_H / 2;
        y2 = ty + NODE_H / 2;
        k = max(30.0, abs(x2 - x1) / 2) * (1.0 if ahead else -1.0);
        return "M"
            + str(x1)
            + " "
            + str(y1)
            + " C"
            + str(x1 + k)
            + " "
            + str(y1)
            + ","
            + str(x2 - k)
            + " "
            + str(y2)
            + ","
            + str(x2)
            + " "
            + str(y2);
    }
    down = ty >= fy;
    x1 = fx + NODE_W / 2;
    x2 = tx + NODE_W / 2;
    y1 = fy + NODE_H if down else fy;
    y2 = ty if down else ty + NODE_H;
    k = max(30.0, abs(y2 - y1) / 2) * (1.0 if down else -1.0);
    return "M"
        + str(x1)
        + " "
        + str(y1)
        + " C"
        + str(x1)
        + " "
        + str(y1 + k)
        + ","
        + str(x2)
        + " "
        + str(y2 - k)
        + ","
        + str(x2)
        + " "
        + str(y2);
}
