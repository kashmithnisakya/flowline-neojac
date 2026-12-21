impl tool_kind(key: str) -> str {
    for t in AGENT_TOOLS {
        if t["key"] == key {
            return t["kind"];
        }
    }
    return "";
}

impl sandbox_ready -> bool {
    return sandbox_host() != "";
}

impl runner_problem(holder: Root, runner: str, model: str) -> dict[str, any] {
    agent = acp_agent(runner);
    if not agent {
        return refusal("no_runner", "Pick the coding agent that does the work.");
    }
    provider = provider_info(agent["provider"])["name"];
    row = rows_by_key(holder).get(agent["provider"]);
    if row is None or not is_connected(row) {
        return refusal(
            "no_key", agent["name"] + " runs on a key for " + provider + ". Save it under Key."
        );
    }
    if model and not model.startswith(agent["provider"] + ":") {
        return refusal("bad_model", agent["name"] + " takes a model of " + provider + " only.");
    }
    return {};
}

impl commands_problem(raw: list[str]) -> dict[str, any] {
    said = [line.strip() for line in raw if line.strip()];
    most = AGENT_SETUP["commands"];
    if len(said) > most {
        return refusal("bad_commands", "Keep it to " + str(most) + " commands.");
    }
    for line in said {
        if len(line) > AGENT_SETUP["command"] or len(line.splitlines()) > 1 {
            return refusal(
                "bad_commands",
                "A command is one line of up to " + str(AGENT_SETUP["command"]) + " characters.",
            );
        }
    }
    return {};
}

impl kept_commands(raw: list[str]) -> list[str] {
    out: list[str] = [];
    for line in raw {
        said = line.strip();
        fits = said and len(said) <= AGENT_SETUP["command"] and len(said.splitlines()) == 1;
        if fits and said not in out {
            out.append(said);
        }
    }
    return out[:AGENT_SETUP["commands"]];
}

impl kept_repo(holder: Root, rid: str) -> str {
    target = resolve(rid);
    return jid(target) if isinstance(target, Repo) and owned(holder, target) else "";
}

impl edit_problem(a: Agent, f: dict[str, any]) -> dict[str, any] {
    model: str = f["model"];
    if len(f["prompt"]) > AGENT_SETUP["prompt"] and f["prompt"] != skill_of(a) {
        most = f"{AGENT_SETUP['prompt']:,}";
        return refusal(
            "too_long",
            f"This skill file has {len(f['prompt']):,} characters. Keep it to " + most + ".",
        );
    }
    if model {
        pk = model.split(":", 1)[0];
        name_ = model.split(":", 1)[1] if ":" in model else "";
        info = provider_info(pk);
        if not info or name_ not in info["models"] {
            return refusal("bad_model", "Pick a model from the list.");
        }
    }
    return commands_problem(f["commands"]);
}

impl model_ready(holder: Root, model: str) -> bool {
    return model in [m[0] for m in read_keys(holder).models];
}

impl starting_skill(a: Agent) -> str {
    said = [s for s in ROLE_SKILLS if s["role"].lower() == a.name.strip().lower()];
    names = [w.name for w in [resolve(sid) for sid in a.steps] if isinstance(w, WorkflowStep)];
    parts: list[str] = [];
    for name in names {
        for known in (said[0]["steps"] if said else []) {
            if known["name"].lower() == name.strip().lower() {
                parts.append("## When a task lands on " + name.strip() + "\n\n" + known["text"]);
            }
        }
    }
    return "\n\n".join([said[0]["lead"]] + parts) if parts else AGENT_DUTIES[0]["prompt"];
}

impl skill_of(a: Agent) -> str {
    said = a.prompt.strip();
    if said == AGENT_DUTIES[0]["prompt"] {
        said = "";
    }
    return ((said or starting_skill(a)) + "\n\n" + a.rules.strip()).strip();
}

impl agent_view(a: Agent) -> AgentView {
    return AgentView(
        id=jid(a),
        name=a.name,
        role_id=a.role_id,
        projects=list(a.projects),
        steps=list(a.steps),
        event=a.event,
        tools=list(a.tools),
        access=dict(a.access),
        mode=a.mode,
        duties=list(a.duties),
        prompt=skill_of(a),
        starting=starting_skill(a),
        model=a.model,
        enabled=a.enabled,
        runs=agent_implements(a),
        updated_at=a.updated_at,
        runner=a.runner,
        commands=list(a.commands),
        repo_id=a.repo_id,
        for_role=a.for_role,
    );
}

impl role_agents(holder: Root, roles: list[Role], steps: list[WorkflowStep]) -> list[Agent] {
    held: list[str] = [];
    for box in [holder --> [?:Agents]] {
        for a in [box --> [?:Agent]] {
            if a.for_role {
                held.append(a.role_id);
            }
        }
    }
    duty: dict[str, any] = {};
    for d in AGENT_DUTIES {
        if d["key"] == "implement" {
            duty = d;
        }
    }
    made: list[Agent] = [];
    ordered = sorted(steps, key=lambda (s: WorkflowStep) { s.sort_order });
    for r in roles {
        mine = [jid(s) for s in ordered if s.owner.strip().lower() == r.name.strip().lower()];
        if jid(r) in held or not mine or not duty {
            continue;
        }
        stamp = now_iso();
        fresh = agents_box(holder) ++> Agent(
            name=r.name,
            role_id=jid(r),
            steps=mine,
            tools=list(duty["tools"]),
            access={"suggest": True, "write": True},
            duties=["implement"],
            model=ROLE_AGENT_MODEL,
            runner=ACP_AGENTS[0]["key"],
            for_role=True,
            created_at=stamp,
            updated_at=stamp,
        );
        on_attached(holder, fresh);
        held.append(jid(r));
        made.append(fresh);
    }
    return made;
}

impl ensure_role_agents(holder: Root) -> list[Agent] {
    agents: list[Agent] = [];
    for box in [holder --> [?:Agents]] {
        agents.extend([box --> [?:Agent]]);
    }
    agents.extend(role_agents(holder, roles_of(holder), steps_of(holder)));
    return agents;
}

impl run_counts(holder: Root, today: str, monday: str) -> dict[str, dict[str, int]] {
    out: dict[str, dict[str, int]] = {};
    since = monday if monday < today else today;
    for box in [holder --> [?:AgentRuns]] {
        for r in [box --> [?:AgentRun, queued_at >= since]] {
            c = out.get(r.responsibility_id, {});
            if not c {
                c = {"today": 0, "working": 0, "runs": 0, "done": 0, "cancelled": 0, "tokens": 0};
                out[r.responsibility_id] = c;
            }
            if r.queued_at >= today {
                c["today"] = c["today"] + 1;
            }
            if r.queued_at >= monday {
                c["runs"] = c["runs"] + 1;
                c["done"] = c["done"] + (1 if r.status == "done" else 0);
                c["cancelled"] = c["cancelled"] + (1 if r.status == "cancelled" else 0);
                c["tokens"] = c["tokens"] + r.tokens_in + r.tokens_out;
            }
        }
        for r in [box --> [?:AgentRun, status == "running"]] {
            c = out.get(r.responsibility_id, {});
            if not c {
                c = {"today": 0, "working": 0, "runs": 0, "done": 0, "cancelled": 0, "tokens": 0};
                out[r.responsibility_id] = c;
            }
            c["working"] = c["working"] + 1;
        }
    }
    return out;
}

impl listed(agents: list[Agent], holder: Root, today: str, monday: str) -> list[AgentView] {
    order: dict[str, float] = {};
    for ro in roles_of(holder) {
        order[jid(ro)] = ro.sort_order;
    }
    rows = sorted([a for a in agents if a.for_role], key=lambda (a: Agent) { jid(a) });
    rows.sort(key=lambda (a: Agent) { order.get(a.role_id, 0.0) });
    counts = run_counts(holder, today, monday);
    views: list[AgentView] = [];
    for a in rows {
        v = agent_view(a);
        c = counts.get(jid(a), {});
        if c {
            v.today = c["today"];
            v.working = c["working"];
            v.week_runs = c["runs"];
            v.week_done = c["done"];
            v.week_cancelled = c["cancelled"];
            v.week_tokens = c["tokens"];
        }
        views.append(v);
    }
    return views;
}

impl ListAgents.start with Root entry {
    today = self.today[:10] or today_iso();
    monday = self.monday[:10] or week_start(today);
    report listed(ensure_role_agents(here), here, today, monday);
    disengage;
}

impl SaveAgent.start with Root entry {
    target = resolve(self.agent_id) if self.agent_id else None;
    if not isinstance(target, Agent) or not owned(here, target) {
        report refusal("not_found", "Unknown agent. Flowline makes one agent for each role.");
        disengage;
    }
    chosen: Agent = target;
    if not chosen.for_role {
        report refusal(
            "older", "This agent was made by hand before each role had its own. It no longer runs."
        );
        disengage;
    }
    if self.role_id != chosen.role_id
        or sorted(self.steps) != sorted(chosen.steps)
        or sorted(self.duties) != sorted(chosen.duties)
    {
        report refusal("fixed_by_role", "An agent's role, steps and duty come from its role.");
        disengage;
    }
    self.prompt = (self.prompt.strip() + "\n\n" + self.rules.strip()).strip();
    problem = edit_problem(
        chosen, {"prompt": self.prompt, "model": self.model, "commands": self.commands}
    );
    if problem {
        report problem;
        disengage;
    }
    visit [chosen];
}

impl SaveAgent.update with Agent entry {
    self.apply(root, here);
    report {"ok": True, "agent": encode(agent_view(here))};
    disengage;
}

impl SaveAgent.apply(holder: Root, a: Agent) {
    if self.prompt != skill_of(a) {
        a.prompt = "" if self.prompt == starting_skill(a) else self.prompt;
        a.rules = "";
    }
    a.model = self.model;
    a.commands = kept_commands(self.commands);
    a.repo_id = kept_repo(holder, self.repo_id);
    if a.enabled and not model_ready(holder, a.model) {
        a.enabled = False;
    }
    a.updated_at = now_iso();
}

impl SetAgentEnabled.start with Root entry {
    target = resolve(self.agent_id);
    if isinstance(target, Agent) and owned(here, target) {
        chosen: Agent = target;
        visit [chosen];
    } else {
        report refusal("not_found", "Unknown agent.");
    }
}

impl SetAgentEnabled.flip with Agent entry {
    if self.enabled and not here.for_role {
        report refusal(
            "older", "This agent was made by hand before each role had its own. It no longer runs."
        );
        disengage;
    }
    if self.enabled and not model_ready(root, here.model) {
        report refusal("no_model", "Save your Anthropic key under Key, and pick a model, first.");
        disengage;
    }
    if self.enabled and not sandbox_ready() {
        report refusal("no_sandbox", "This server is not set up to run agents.");
        disengage;
    }
    here.enabled = self.enabled;
    here.updated_at = now_iso();
    report {"ok": True, "agent": encode(agent_view(here))};
    disengage;
}
