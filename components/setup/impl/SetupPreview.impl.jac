impl stepsOf(choice: str) -> list[dict[str, any]] {
    for t in FLOW_LINE_TEMPLATES {
        if t["key"] == choice {
            return t["steps"];
        }
    }
    return [];
}

impl previewLabel(org: str, project: str, people: list[str], steps: list[dict[str, any]]) -> str {
    said: list[str] = [
        ("Workspace " + org) if org else "Workspace not named yet",
        ("Project " + project) if project else "Project not named yet",
    ];
    if len(people) == 0 {
        said.append("No people yet");
    } elif len(people) == 1 {
        said.append("1 person: " + people[0]);
    } else {
        said.append(str(len(people)) + " people: " + ", ".join(people));
    }
    if len(steps) > 0 {
        said.append("Steps: " + ", ".join([str(s["name"]) for s in steps]));
    } else {
        said.append("Steps not chosen yet");
    }
    return ". ".join(said) + ".";
}

impl SetupPreview(
    org: str, project: str, people: list[str], choice: str, loading: bool = False
) -> JsxElement {
    chosen = stepsOf(choice);
    return <figure
        data-setup-preview="true"
        className="@container mt-10 flex min-w-0 flex-col gap-3 rounded-xl border border-border-subtle bg-bg-surface p-4 lg:sticky lg:top-20 lg:mt-0 lg:p-6 xl:p-8"
    >
        <figcaption className="meta">Preview</figcaption>
        <div
            role="img"
            aria-busy={loading}
            aria-label={"Loading your answers so far." if loading else previewLabel(org, project, people, chosen)}
            className="flex min-w-0 flex-col overflow-hidden rounded-md border bg-bg-elevated text-[13px] [--kind-knockout:var(--bg-elevated)] @min-[29rem]:min-h-[21rem] @min-[29rem]:flex-row"
        >
            <PreviewSide org={org} project={project} />
            <PreviewBoard project={project} people={people} steps={chosen} waiting={loading} />
        </div>
    </figure>;
}
