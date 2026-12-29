impl decide(asked: dict[str, any], policy: dict[str, any], work: str) -> Verdict {
    given = asked.get("toolCall");
    step: dict[str, any] = given if isinstance(given, dict) else {};
    kind = str(step.get("kind") or "other");
    paths = paths_of(step);
    for path in paths {
        trouble = outside(path, work);
        if trouble {
            return Verdict(say="reject", why=trouble);
        }
    }
    if kind in READS {
        return Verdict(say="allow");
    }
    if policy.get("edit") != True {
        return Verdict(say="reject", why=ONLY_READS);
    }
    if kind == "execute" and listed(command_of(step), policy.get("commands")) {
        return Verdict(say="allow");
    }
    if kind in FILE_KINDS and not paths {
        return unwatched(Verdict(say="ask", why=NO_FILE), policy);
    }
    mode = "apply" if policy.get("mode") == "apply" else "suggest";
    said = RULES.get(kind, {}).get(mode, "ask");
    return unwatched(
        Verdict(say=said, why="" if said == "allow" else NEEDS_PERSON), policy
    );
}

impl unwatched(said: Verdict, policy: dict[str, any]) -> Verdict {
    if said.say == "ask" and policy.get("nobody") == True {
        return Verdict(say="reject", why=NOBODY);
    }
    return said;
}

impl paths_of(step: dict[str, any]) -> list[str] {
    found: list[str] = [];
    places = step.get("locations");
    for place in places if isinstance(places, list) else [] {
        if isinstance(place, dict)
            and isinstance(place.get("path"), str)
            and place["path"]
        {
            found.append(place["path"]);
        }
    }
    raw = step.get("rawInput");
    for key in PATH_KEYS if isinstance(raw, dict) else [] {
        if isinstance(raw.get(key), str) and raw[key] {
            found.append(raw[key]);
        }
    }
    return found;
}

impl outside(path: str, work: str) -> str {
    top = os.path.realpath(work);
    full = os.path.realpath(os.path.join(top, path));
    if full != top and not full.startswith(top + os.sep) {
        return OUTSIDE;
    }
    git = os.path.join(top, ".git");
    if full == git or full.startswith(git + os.sep) {
        return IN_GIT;
    }
    return "";
}

impl command_of(step: dict[str, any]) -> str {
    raw = step.get("rawInput");
    said = raw.get("command") if isinstance(raw, dict) else None;
    if isinstance(said, list) {
        return " ".join([str(word) for word in said]);
    }
    return said if isinstance(said, str) else "";
}

impl listed(command: str, commands: any) -> bool {
    said = command.strip();
    if not said or any([mark in said for mark in CHAINS]) {
        return False;
    }
    for given in commands if isinstance(commands, list) else [] {
        known = str(given).strip();
        if known and (said == known or said.startswith(known + " ")) {
            return True;
        }
    }
    return False;
}

impl allowance(options: any) -> dict[str, any] {
    for o in options if isinstance(options, list) else [] {
        if isinstance(o, dict) and o.get("kind") == "allow_once" and o.get("optionId") {
            return {"outcome": "selected", "optionId": o["optionId"]};
        }
    }
    return {};
}

impl refusal(options: any) -> dict[str, any] {
    offered: list[any] = options if isinstance(options, list) else [];
    for kind in REJECTS {
        for o in offered {
            if isinstance(o, dict) and o.get("kind") == kind and o.get("optionId") {
                return {"outcome": "selected", "optionId": o["optionId"]};
            }
        }
    }
    return {"outcome": "cancelled"};
}

impl once_options(options: any) -> list[dict[str, str]] {
    found: list[dict[str, str]] = [];
    for o in options if isinstance(options, list) else [] {
        if isinstance(o, dict)
            and o.get("kind") in ONCE
            and isinstance(o.get("optionId"), str)
        {
            found.append({
                "id": o["optionId"],
                "name": str(o.get("name") or ""),
                "kind": o["kind"],
            });
        }
    }
    return found;
}
