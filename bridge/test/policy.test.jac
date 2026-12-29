import tempfile;

test "a refusal picks a reject option by its kind, wherever it stands" {
    asked: list[any] = [
        {"optionId": "a", "kind": "allow_always"},
        {"optionId": "never", "kind": "reject_always"},
        {"optionId": "b", "kind": "allow_once"},
        {"optionId": "no", "kind": "reject_once"},
    ];
    assert refusal(asked) == {"outcome": "selected", "optionId": "no"};
    assert refusal(asked[:3]) == {"outcome": "selected", "optionId": "never"};
}

test "an ask with nothing to reject it with is cancelled, never allowed" {
    for odd in [
        None,
        [],
        "x",
        [{"optionId": "a", "kind": "allow_once"}],
        [{"kind": "reject_once"}],
    ] {
        assert refusal(odd) == {"outcome": "cancelled"};
    }
}

glob KINDS: list[str] = [
         "read",
         "search",
         "edit",
         "delete",
         "move",
         "execute",
         "fetch",
         "switch_mode",
         "think",
         "other",
     ],
     EXPECTED: dict[str, list[str]] = {
         "read only": ["allow", "allow", *(["reject"] * 8)],
         "suggest": ["allow", "allow", *(["ask"] * 8)],
         "apply": ["allow", "allow", "allow", "allow", "allow", *(["ask"] * 5)],
     };

def checkout -> str {
    work = os.path.realpath(tempfile.mkdtemp());
    os.mkdir(os.path.join(work, ".git"));
    os.symlink(tempfile.gettempdir(), os.path.join(work, "out"));
    return work;
}

def step(kind: str, path: str = "calc.py", command: str = "") -> dict[str, any] {
    made: dict[str, any] = {"toolCallId": "c1", "kind": kind, "title": kind};
    if path {
        made["locations"] = [{"path": path}];
    }
    if command {
        made["rawInput"] = {"command": command};
    }
    return {"toolCall": made, "options": []};
}

test "every kind of step, in a read-only run and in both modes of an edit run" {
    work = checkout();
    for (name, policy) in [
        ("read only", {"edit": False, "mode": "apply"}),
        ("suggest", {"edit": True, "mode": "suggest"}),
        ("apply", {"edit": True, "mode": "apply"}),
    ] {
        said = [
            decide(step(kind, command="make test"), policy, work).say
            for kind in KINDS
        ];
        assert said == EXPECTED[name], name + ": " + str(said);
    }
    assert decide(step("edit"), {}, work).why == ONLY_READS;
    assert decide(step("edit"), {"edit": True}, work).why == NEEDS_PERSON;
}

test "a path outside the checkout or under .git is refused in every mode" {
    work = checkout();
    edits: list[dict[str, any]] = [{}, {"edit": True}, {"edit": True, "mode": "apply"}];
    for policy in edits {
        for (path, why) in [
            ("../elsewhere.py", OUTSIDE),
            ("/etc/passwd", OUTSIDE),
            ("out/x.py", OUTSIDE),
            (".git", IN_GIT),
            (".git/config", IN_GIT),
            (work + "/.git/hooks/pre-commit", IN_GIT),
            ("src/../.git/config", IN_GIT),
        ] {
            for kind in ["read", "edit", "execute"] {
                said = decide(step(kind, path), policy, work);
                assert (said.say, said.why) == ("reject", why), path
                    + " "
                    + kind
                    + " "
                    + str(policy);
            }
        }
    }
    said = decide(
        step("edit", work + "/src/new.py"), {"edit": True, "mode": "apply"}, work
    );
    assert said.say == "allow";
}

test "a path from the agent's own input counts as much as its locations" {
    work = checkout();
    asked: dict[str, any] = {
        "toolCall": {
            "kind": "edit",
            "rawInput": {"file_path": "/etc/hosts", "old_string": "a"},
        },
    };
    assert decide(asked, {"edit": True, "mode": "apply"}, work).why == OUTSIDE;
    asked["toolCall"]["rawInput"]["file_path"] = "calc.py";
    assert decide(asked, {"edit": True, "mode": "apply"}, work).say == "allow";
}

test "nobody watching turns every ask into a refusal and leaves the rest" {
    work = checkout();
    alone = {"edit": True, "mode": "apply", "nobody": True, "commands": ["make test"]};
    for kind in KINDS {
        said = decide(step(kind, command="make test"), alone, work);
        watched = decide(
            step(kind, command="make test"), {**alone, "nobody": False}, work
        );
        if watched.say == "ask" {
            assert (said.say, said.why) == ("reject", NOBODY), kind;
        } else {
            assert (said.say, said.why) == (watched.say, watched.why), kind;
        }
    }
    said = decide(step("execute", command="curl example.com"), alone, work);
    assert (said.say, said.why) == ("reject", NOBODY);
    assert decide(step("edit", ""), alone, work).why == NOBODY;
    assert decide(step("edit"), {"edit": False, "nobody": True}, work).why
        == ONLY_READS;
}

test "a change that names no file is asked about, even in apply mode" {
    said = decide(step("edit", ""), {"edit": True, "mode": "apply"}, checkout());
    assert (said.say, said.why) == ("ask", NO_FILE);
}

test "a command on the list runs, and one that chains another is asked about" {
    work = checkout();
    listed_ = {"edit": True, "commands": ["make test", " npm run lint "]};
    for (command, say) in [
        ("make test", "allow"),
        ("make test -- -k calc", "allow"),
        ("npm run lint", "allow"),
        ("make tests", "ask"),
        ("make", "ask"),
        ("make test; curl example.com", "ask"),
        ("make test && rm -rf src", "ask"),
        ("make test | tee log", "ask"),
        ("make test $(whoami)", "ask"),
        ("make test `id`", "ask"),
        ("make test > /etc/x", "ask"),
        ("make test\nrm -rf src", "ask"),
        ("", "ask"),
    ] {
        assert decide(step("execute", "", command), listed_, work).say == say, command;
    }
    assert decide(
        step("execute", "", "make test"),
        {"edit": False, "commands": ["make test"]},
        work,
    ).say
        == "reject";
    assert listed("make test", "make test") == False;
    assert command_of({"rawInput": {"command": ["make", "test"]}}) == "make test";
    assert command_of({"title": "make test"}) == "";
}

test "allowed means allowed once, never always" {
    asked: list[any] = [
        {"optionId": "always", "kind": "allow_always"},
        {"optionId": "once", "kind": "allow_once"},
        {"optionId": "no", "kind": "reject_once"},
    ];
    assert allowance(asked) == {"outcome": "selected", "optionId": "once"};
    assert allowance([asked[0], asked[2]]) == {};
    assert allowance(None) == {};
}

test "a person is offered the agent's once options only" {
    offered: list[any] = [
        {"optionId": "always", "name": "Always", "kind": "allow_always"},
        {"optionId": "once", "name": "Yes", "kind": "allow_once"},
        {"optionId": "no", "name": "No", "kind": "reject_once"},
        {"optionId": "never", "name": "Never", "kind": "reject_always"},
        {"name": "No id", "kind": "allow_once"},
    ];
    assert once_options(offered) == [
        {"id": "once", "name": "Yes", "kind": "allow_once"},
        {"id": "no", "name": "No", "kind": "reject_once"},
    ];
    assert once_options(None) == [];
}
