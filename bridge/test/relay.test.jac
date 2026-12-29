def chunk(text: str, ref: str = "m1") -> dict[str, any] {
    return {
        "sessionUpdate": "agent_message_chunk",
        "messageId": ref,
        "content": {"type": "text", "text": text},
    };
}

def step(ref: str, **more: any) -> dict[str, any] {
    return {"sessionUpdate": "tool_call_update", "toolCallId": ref, **more};
}

def made(seq: int = 0) -> Relay {
    return Relay(seq=seq, folder="/work", secrets=["sk-secret-value"]);
}

test "numbers carry on from the job's, and what is stored is not sent again" {
    r = made(41);
    r.notice("one");
    r.notice("two");
    assert [e["seq"] for e in r.batch(100)] == [42, 43];
    r.stored(42);
    assert [e["title"] for e in r.batch(100)] == ["two"];
    r.stored(43);
    assert r.batch(100) == [];
}

test "a step that moves before it is sent stays one event" {
    r = made();
    r.hear({
        "sessionUpdate": "tool_call",
        "toolCallId": "c1",
        "kind": "read",
        "title": "Read File",
    });
    r.hear(step("c1", title="Read calc.py", locations=[{"path": "/work/lib/calc.py"}]));
    r.hear(step("c1", status="completed"));
    assert r.batch(100) == [
        {
            "kind": "step",
            "ref": "c1",
            "tool": "read",
            "title": "Read calc.py",
            "status": "completed",
            "path": "lib/calc.py",
            "seq": 1,
        },
    ];
}

test "a step that moves after it is sent is a new event with the change alone" {
    r = made();
    r.hear({
        "sessionUpdate": "tool_call",
        "toolCallId": "c1",
        "kind": "read",
        "title": "Read",
    });
    r.batch(100);
    r.hear(step("c1", status="completed"));
    assert r.batch(100)[1] == {
        "kind": "step",
        "ref": "c1",
        "status": "completed",
        "seq": 2,
    };
}

test "an update that changes nothing shown is no event" {
    r = made();
    r.hear(step("c1", rawInput={"command": "ls"}, content=[]));
    r.hear({
        "sessionUpdate": "agent_thought_chunk",
        "content": {"type": "text", "text": "hm"},
    });
    r.hear({"sessionUpdate": "available_commands_update", "availableCommands": []});
    r.hear({"sessionUpdate": "tool_call_update", "status": "completed"});
    assert r.batch(100) == [];
}

test "a path outside the checkout stays whole" {
    r = made();
    r.hear(step("c1", locations=[{"path": "/workshop/a"}]));
    assert r.batch(100)[0]["path"] == "/workshop/a";
}

test "chunks are joined into their message, and the last one is the summary" {
    r = made();
    for part in ["I ", "read ", "it."] {
        r.hear(chunk(part));
        r.hear({"sessionUpdate": "usage_update", "used": 5, "size": 10});
    }
    r.hear(chunk("Done.", "m2"));
    assert r.batch(100) == [
        {"kind": "message", "ref": "m1", "body": "I read it.", "seq": 1},
    ];
    r.end_words();
    assert r.batch(100)[1]["body"] == "Done.";
    assert r.summary == "Done.";
    assert r.usage == {"used": 5, "size": 10};
}

test "a long message goes out in parts cut at a space, and nothing is lost" {
    r = made();
    said = "word " * 2500;
    r.hear(chunk(said));
    r.end_words();
    parts = [e["body"] for e in r.batch(100)];
    assert "".join(parts) == said;
    assert len(parts) == 4;
    assert all([len(p) <= MESSAGE_CHARS and p.endswith(" ") for p in parts]);
    assert r.summary == said[:SUMMARY_CHARS];
}

test "a message still being said goes out once it has waited" {
    r = made();
    r.hear(chunk("half a sen"));
    assert r.batch(100) == [];
    r.words_since -= MESSAGE_SECONDS;
    assert [e["body"] for e in r.batch(100)] == ["half a "];
    r.hear(chunk("tence"));
    r.end_words();
    assert r.batch(100)[1]["body"] == "sentence";
}

test "a plan is one event with its entries" {
    r = made();
    r.hear({
        "sessionUpdate": "plan",
        "entries": [{"content": "Read", "status": "in_progress"}],
    });
    r.hear({
        "sessionUpdate": "plan",
        "entries": [{"content": "Read", "status": "completed"}, "x"],
    });
    sent = r.batch(100);
    assert len(sent) == 1;
    assert json.loads(sent[0]["body"]) == [{"text": "Read", "status": "completed"}];
}

test "a secret never leaves" {
    r = made();
    r.hear(chunk("the key is sk-secret-"));
    r.hear(chunk("value, keep it"));
    r.hear(step("c1", title="echo sk-secret-value"));
    r.hear({"sessionUpdate": "plan", "entries": [{"content": "use sk-secret-value"}]});
    assert "sk-secret-value" not in json.dumps(r.batch(100));
    assert r.hide(r.summary) == "the key is [hidden], keep it";
}

test "a batch holds no more than it is asked for" {
    r = made();
    for n in range(5) {
        r.notice(str(n));
    }
    assert [e["seq"] for e in r.batch(2)] == [1, 2];
}

test "a tool call is one step, however often it moves" {
    r = made();
    r.hear({
        "sessionUpdate": "tool_call",
        "toolCallId": "c1",
        "kind": "read",
        "title": "Read",
    });
    r.hear(step("c1", status="completed"));
    r.hear(step("c2", status="completed"));
    r.hear(chunk("Done."));
    assert r.steps == 2 and r.usage == {"steps": 2};
}

test "a run's own cap on events is the job's" {
    r = Relay(seq=0, folder="/work", most=3);
    for n in range(10) {
        r.hear(step("c" + str(n), status="completed"));
    }
    sent = r.batch(100);
    assert len(sent) == 4 and sent[-1]["title"].startswith("Too many steps");
}

test "a run that never stops talking is cut off once, with a notice" {
    r = made();
    for n in range(EVENTS_MOST + 50) {
        r.hear(step("c" + str(n), status="completed"));
    }
    r.notice("The end");
    sent = r.batch(EVENTS_MOST * 2);
    assert len(sent) == EVENTS_MOST + 2;
    assert sent[-2]["title"].startswith("Too many steps")
        and sent[-1]["title"] == "The end";
}
