"""Sample content for the landing page's product picture: a made-up project on the Software team's line."""

obj:pub ShotStep {
    has name: str,
        kind: str,
        color: str,
        count: int;
}

obj:pub ShotRow {
    has title: str,
        step: int,
        role: str = "",
        gh: str = "",
        due: str = "",
        working: bool = False;
}

glob:pub SHOT_STEPS: list[ShotStep] = [
    ShotStep(name="Incoming", kind="start", color="sky", count=12),
    ShotStep(name="Ready", kind="start", color="indigo", count=4),
    ShotStep(name="Building", kind="active", color="amber", count=3),
    ShotStep(name="In review", kind="handoff", color="indigo", count=2),
    ShotStep(name="Done", kind="done", color="emerald", count=40),
];

glob:pub SHOT_ROWS: list[ShotRow] = [
    ShotRow(
        title="Fix board scroll on Safari",
        step=2,
        role="Model Pilot Engineer",
        gh="#212",
        due="Dec 22",
        working=True,
    ),
    ShotRow(
        title="Rate limit the coupon lookup",
        step=2,
        role="Model Pilot Engineer",
        gh="#205",
        due="Dec 23",
    ),
    ShotRow(title="Add export to CSV", step=1, role="Product Engineer", gh="#208", due="Jan 6"),
    ShotRow(
        title="Retry failed webhooks with backoff",
        step=3,
        role="Product Engineer",
        gh="PR #87",
        due="Dec 20",
    ),
    ShotRow(title="Guest checkout on mobile", step=0, gh="#214"),
];
