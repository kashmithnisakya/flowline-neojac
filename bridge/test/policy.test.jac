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
