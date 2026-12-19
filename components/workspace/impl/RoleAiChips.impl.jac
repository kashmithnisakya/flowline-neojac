impl chipName(key: str) -> str {
    for known in AI_RESPONSIBILITIES {
        if known["key"] == key {
            return known["name"];
        }
    }
    return key;
}

impl RoleAiChips(role: str, items: list[ResponsibilityView]) -> JsxElement {
    if len(items) == 0 {
        return <Link
            to={"/ai?tab=runs&role=" + encodeURIComponent(role)}
            aria-label={"Add AI to " + role}
            className="-ml-1.5 inline-flex h-[22px] items-center gap-1 rounded-md px-1.5 text-meta whitespace-nowrap text-text-secondary transition-colors hover:bg-bg-hover hover:text-text-primary"
        ><span aria-hidden="true">+</span>Add AI</Link>;
    }
    return <div className="flex flex-wrap items-center gap-1.5 max-lg:gap-y-6">
        {
            for item in items {
                <Link
                    key={item.id}
                    to="/ai?tab=runs"
                    className={"ai-chip" if item.enabled else "ai-chip ai-chip-settled"}
                ><AiMark />{chipName(item.key) + ("" if item.enabled else ", off")}</Link>
            }
        }
    </div>;
}
