impl HowItWorks -> JsxElement {
    return <section id="how" className="border-t">
        <div className="lp-wrap flex flex-col gap-6 py-16">
            <h2 className="text-page font-semibold">How it works</h2>
            <ol className="grid gap-6 md:grid-cols-3">
                {
                    for (i, s) in enumerate(HOW_STEPS) {
                        <li
                            key={s[0]}
                            className="flex flex-col gap-1 border-l-2 border-border-strong pl-4"
                        >
                            <span className="num text-meta text-text-tertiary">
                                {"Step " + str(i + 1)}
                            </span>
                            <h3 className="text-reading font-semibold">{s[0]}</h3>
                            <p className="text-ui leading-[1.55] text-text-secondary">
                                {s[1]}
                            </p>
                        </li>
                    }
                }
            </ol>
        </div>
    </section>;
}
