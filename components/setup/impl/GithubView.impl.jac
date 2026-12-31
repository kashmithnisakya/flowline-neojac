impl GithubView(
    at: dict[str, any],
    onPick: Callable[[str], any],
    onBring: Callable[[bool], any],
    onConnect: Callable[[], any],
    onLink: Callable[[], any],
    onNext: Callable[[], any],
    onBack: Callable[[], any],
) -> JsxElement {
    linked = str(at["linked"]);
    state = "loading"
        if at["loading"]
        else (
            "unset"
                if len(at["gaps"]) > 0
                else (
                    "linked"
                        if linked
                        else (
                            "connect"
                                if not at["connected"]
                                else ("pick" if len(at["rows"]) > 0 else "none")
                        )
                )
        );
    projectName = str(at["projectName"]);
    words = {
        "unset": "This server is not set up for GitHub yet: whoever runs it adds the "
            "GitHub App's settings. You can connect later in Settings.",
        "connect": "On GitHub you choose the repositories Flowline may read, then you "
            "come back here.",
        "linked": linked + " is linked to " + projectName + ".",
        "none": "The installation lets Flowline read no repository yet. Add one on "
            "GitHub, or link it later.",
    };
    return <div data-setup-github={state} className="flex flex-col gap-6">
        <StepTitle
            title="Bring in your issues"
            sub={"Connect GitHub and pick the repository for " + projectName + ". Its open issues become tasks on " + at["landing"] + "."}
        />
        {
            if state == "loading" {
                <Skeleton key="wait" className="h-32 w-full" />
            } elif state == "pick" {
                <GithubPick
                    key="pick"
                    rows={at["rows"]}
                    picked={at["picked"]}
                    bring={at["bring"]}
                    onPick={onPick}
                    onBring={onBring}
                />
            } else {
                <p key="say" className="text-reading text-text-secondary">
                    {words[state]}
                </p>
            }
        }
        {
            if at["problem"] {
                <SaveError key="err" message={at["problem"]} />
            }
        }
        <StepFoot
            act={"Connect GitHub" if state == "connect" else "Continue"}
            busy={at["busy"] or at["loading"]}
            onAct={onConnect if state == "connect" else (onLink if state == "pick" else onNext)}
            skipLabel={"Skip GitHub for now" if state in ["connect", "pick"] else ""}
            onSkip={onNext}
            onBack={onBack}
        />
    </div>;
}
