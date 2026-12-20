impl onPhone -> bool {
    w: any = window;
    return bool(w.matchMedia("(max-width: 1023.98px)").matches);
}

impl slideTo(start: float, moved: float, width: float) -> float {
    dx = start + moved;
    if dx > 0.0 {
        return 0.0;
    }
    if dx < -width {
        return -width - (-width - dx) / 4.0;
    }
    return dx;
}

impl restAt(dx: float, width: float) -> float {
    return -width if dx < -width / 2.0 else 0.0;
}
