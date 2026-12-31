impl EdgeFacts(
    route: str = "", label: str = "", carries: str = "", moves: str = ""
) -> JsxElement {
    return <div className="flex flex-col gap-2">
        <p className="text-meta text-text-secondary">{route}</p>
        {
            if label {
                <p key="label" className="text-ui font-medium text-pretty">{label}</p>
            }
        }
        <div className="flex flex-col gap-0.5 text-meta text-text-secondary">
            {
                if carries {
                    <p key="carries" data-fact="carries">
                        {"Carries the " + ("PR" if carries == "PR" else "issue") + "."}
                    </p>
                }
            }
            <p data-fact="moves" className="first-letter:uppercase">
                {(moves or "moved by hand") + "."}
            </p>
        </div>
    </div>;
}
