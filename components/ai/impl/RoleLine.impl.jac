impl respName(key: str) -> str {
    for known in AI_RESPONSIBILITIES {
        if known["key"] == key {
            return known["name"];
        }
    }
    return key;
}

impl respWords(r: ResponsibilityView, steps: list[StepView]) -> str {
    names = [s.name for s in steps if s.id in r.on_steps];
    reach = "May request changes" if r.mode == "request_changes" else "Comments only";
    return reach + ", on " + (", ".join(names) if len(names) > 0 else "every step it owns");
}

impl turn(roleId: str, kept: ResponsibilityView | None, key: str, wanted: bool) -> bool {
    try {
        result = await (
            root spawn SaveResponsibility(
                responsibility_id=kept.id if kept else "",
                role_id=roleId,
                key=key,
                enabled=wanted,
                on_steps=kept.on_steps if kept else [],
                instructions=kept.instructions if kept else "",
                mode=kept.mode if kept else "comment",
                model=kept.model if kept else "",
            )
        );
        answer: any = result.reports[0] if result.reports else None;
        if answer and answer["ok"] {
            return True;
        }
    } except Exception as e {
        return False;
    }
    return False;
}

impl RoleLine(
    role: RoleView,
    owned: list[StepView],
    held: list[ResponsibilityView],
    onEdit: Callable[[str], any],
    onChanged: Callable[[], any],
) -> JsxElement {
    has flipping: str = "",
        target: bool = False;

    def mine(key: str) -> ResponsibilityView | None {
        found = [x for x in held if x.key == key];
        return found[0] if len(found) > 0 else None;
    }
    async def flip(key: str, wanted: bool) {
        if flipping {
            return;
        }
        flipping = key;
        target = wanted;
        if await turn(role.id, mine(key), key, wanted) {
            await onChanged();
        } else {
            toast.error("Could not change " + respName(key).lower() + " for " + role.name);
        }
        flipping = "";
    }
    def isOn(key: str) -> bool {
        if flipping == key {
            return target;
        }
        kept = mine(key);
        return kept.enabled if kept else False;
    }

    return <tr data-role={role.name}>
        <td className="align-top!">
            <div className="flex min-w-0 flex-col items-start gap-0.5">
                <span className={FIRST + " font-medium [overflow-wrap:anywhere]"}>{role.name}</span>
                {
                    for r in held {
                        <button
                            key={r.id}
                            type="button"
                            tabIndex={0}
                            aria-label={respWords(r, owned) + ": edit " + respName(r.key).lower() + " for " + role.name}
                            className="text-left text-[12.5px] text-text-secondary underline-offset-2 hover:underline"
                            onClick={lambda { onEdit(r.id) }}
                        >{respWords(r, owned)}</button>
                    }
                }
            </div>
        </td>
        <td className="align-top!">
            <span
                className={FIRST + " flex-wrap gap-x-1 " + ("text-text-secondary" if len(owned) > 0 else "text-text-tertiary")}
            >
                {
                    for (i, s) in enumerate(owned) {
                        <span key={s.id} className="whitespace-nowrap">
                            {s.name + ("," if i < len(owned) - 1 else "")}
                        </span>
                    }
                }
                {
                    if len(owned) == 0 {
                        <span key="none" className="whitespace-nowrap">No step yet</span>
                    }
                }
            </span>
        </td>
        {
            for c in AI_RESPONSIBILITIES {
                <td key={c["key"]} className="align-top!">
                    <span className={FIRST}>
                        <Switch
                            size="sm"
                            tabIndex={0}
                            aria-label={c["name"] + " for " + role.name}
                            checked={isOn(c["key"])}
                            aria-busy={flipping == c["key"]}
                            onCheckedChange={lambda (v: bool) { launch(flip(c["key"], v)); }}
                        />
                    </span>
                </td>
            }
        }
    </tr>;
}
