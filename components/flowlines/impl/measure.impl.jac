impl textWidth(text: str, font: str, perChar: float) -> float {
    key = font + "|" + text;
    cache: dict[str, float] = MEASURE["cache"];
    if key in cache {
        return cache[key];
    }
    width = float(len(text)) * perChar;
    w: any = window;
    if w and w.document {
        ctx: any = MEASURE["ctx"];
        if not ctx {
            cv: any = w.document.createElement("canvas");
            ctx = cv.getContext("2d");
            MEASURE["ctx"] = ctx;
        }
        if ctx {
            ctx.font = font;
            width = float(ctx.measureText(text).width);
        }
    }
    cache[key] = width;
    return width;
}

impl clearMeasure {
    MEASURE["cache"] = {};
}
