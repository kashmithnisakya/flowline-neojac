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
