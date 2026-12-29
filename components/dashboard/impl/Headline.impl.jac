impl joiner(i: int, n: int) -> str {
    if i == 0 {
        return "";
    }
    return " and " if i == n - 1 else ", ";
}

impl headlineParts(
    late: int, blocked: int, review: int, due: int
) -> list[dict[str, any]] {
    parts: list[dict[str, any]] = [];
    noun = "";
    if late > 0 {
        parts.append({
            "text": "1 task is late" if late == 1 else str(late) + " tasks are late",
            "alarm": True,
        });
    }
    if blocked > 0 {
        noun = "" if len(parts) > 0 else (" task" if blocked == 1 else " tasks");
        parts.append({
            "text": str(blocked)
                + noun
                + (" is blocked" if blocked == 1 else " are blocked"),
            "alarm": True,
        });
    }
    if review > 0 {
        noun = "" if len(parts) > 0 else (" task" if review == 1 else " tasks");
        parts.append({
            "text": str(review)
                + noun
                + (" waits on review" if review == 1 else " wait on review"),
            "alarm": False,
        });
    }
    if len(parts) > 0 {
        return parts;
    }
    if due > 0 {
        return [
            {
                "text": "Nothing is late. "
                    + str(due)
                    + (" task is" if due == 1 else " tasks are")
                    + " due this week",
                "alarm": False,
            },
        ];
    }
    return [{"text": "Nothing is late, blocked or waiting on review", "alarm": False}];
}

impl Headline(parts: list[dict[str, any]], placeholder: bool = False) -> JsxElement {
    if placeholder {
        return <Skeleton className="my-1 h-[18px] w-80 max-w-full" />;
    }
    n = len(parts);
    return <p
        className="font-display text-page font-semibold tracking-[-0.015em] text-balance"
        data-overview-headline=""
    >
        {
            for (i, part) in enumerate(parts) {
                <span key={str(i)}>
                    {joiner(i, n)}
                    <span className={"text-danger" if part["alarm"] else ""}>
                        {part["text"]}
                    </span>
                </span>
            }
        }
        {"."}
    </p>;
}
