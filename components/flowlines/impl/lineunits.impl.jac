impl labelOf(s: StepView, i: int) -> dict[str, any] {
    said = s.next_labels[i] if i < len(s.next_labels) else "";
    carried = s.next_carries[i] if i < len(s.next_carries) else "";
    trigger = s.next_triggers[i] if i < len(s.next_triggers) else "";
    wanted = s.next_github_labels[i] if i < len(s.next_github_labels) else "";
    tag = CARRY_LABEL[carried] if carried in CARRY_LABEL else "";
    text = said or tag or ("auto" if trigger else "");
    return {
        "text": text,
        "label": said,
        "tag": tag,
        "note": triggerNote(trigger, wanted),
        "w": textWidth(text, CHIP_FONT, 6.2) + 4.0 if text else 0.0,
    };
}

impl lineUnits(steps: list[StepView]) -> dict[str, any] {
    byId: dict[str, StepView] = {};
    unitW: dict[str, float] = {};
    unitH: dict[str, float] = {};
    for s in steps {
        byId[s.id] = s;
        nameW = textWidth(s.name, NAME_FONT, 7.6);
        metaW = textWidth(stationMeta(s), META_FONT, 6.6);
        wide = nameW if nameW > metaW else metaW;
        tall = MARK_HALF + WORDS_H;
        if len(s.ai) > 0 {
            chipW = textWidth(", ".join(s.ai), CHIP_FONT, 6.6) + 40.0;
            if chipW > wide {
                wide = chipW;
            }
            tall = tall + AI_CHIP_H;
        }
        unitW[s.id] = (wide if wide > 32.0 else 32.0) + UNIT_PAD_X * 2.0;
        unitH[s.id] = tall;
    }
    labels: dict[str, dict[str, any]] = {};
    labelW: dict[str, float] = {};
    for s in steps {
        for (i, nid) in enumerate(s.next_ids) {
            if nid in byId {
                said = labelOf(s, i);
                said["route"] = s.name + " to " + byId[nid].name;
                labels[s.id + ">" + nid] = said;
                labelW[s.id + ">" + nid] = float(said["w"]);
            }
        }
    }
    return {"unitW": unitW, "unitH": unitH, "labels": labels, "labelW": labelW};
}

impl wireLooks(
    wires: list[dict[str, any]], labels: dict[str, dict[str, any]], selectedId: str
) -> list[dict[str, any]] {
    looks: list[dict[str, any]] = [];
    for wire in wires {
        key = str(wire["key"]);
        lit = bool(selectedId) and (wire["from"] == selectedId or wire["to"] == selectedId);
        soft = bool(wire["soft"]);
        tone = "text-foreground" if lit else ("text-wire" if soft else "text-text-secondary");
        looks.append({
            **wire,
            "lit": lit,
            "tone": tone,
            "width": (2.0 if soft else 2.5) if lit else (1.5 if soft else 2.0),
            "said": labels[key] if key in labels else {"text": ""},
        });
    }
    return looks;
}
