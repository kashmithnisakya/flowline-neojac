"""Sample content for the landing page's product picture: a made-up project on the
Software team's line."""

obj:pub ShotStep {
    has name: str,
        kind: str,
        color: str,
        count: int,
        owner: str = "";
}

obj:pub ShotRow {
    has title: str,
        step: int,
        gh: str = "",
        due: str = "",
        working: bool = False;
}

glob:pub SHOT_STEPS: list[ShotStep] = [
    ShotStep(name="Incoming", kind="start", color="sky", count=12),
    ShotStep(
        name="Ready", kind="start", color="indigo", count=4, owner="Product Engineer"
    ),
    ShotStep(
        name="Building",
        kind="active",
        color="amber",
        count=3,
        owner="Model Pilot Engineer",
    ),
    ShotStep(
        name="In review",
        kind="handoff",
        color="indigo",
        count=2,
        owner="Product Engineer",
    ),
    ShotStep(name="Done", kind="done", color="emerald", count=40),
];

glob:pub SHOT_ROWS: list[ShotRow] = [
    ShotRow(
        title="Fix board scroll on Safari",
        step=2,
        gh="#212",
        due="Dec 22",
        working=True,
    ),
    ShotRow(title="Rate limit the coupon lookup", step=2, gh="#205", due="Dec 23"),
    ShotRow(title="Add export to CSV", step=1, gh="#208", due="Jan 6"),
    ShotRow(
        title="Retry failed webhooks with backoff", step=3, gh="PR #87", due="Dec 20"
    ),
];
