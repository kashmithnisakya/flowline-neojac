impl FeatureCards -> JsxElement {
    return <section id="product" className="border-t">
        <div className="lp-wrap flex flex-col gap-6 py-16">
            <h2 className="text-page font-semibold">Built around one way of working</h2>
            <div className="grid gap-4 md:grid-cols-3">
                {
                    for p in PROMISES {
                        <div key={p.title} className="surface flex flex-col gap-2 p-6">
                            <h3 className="text-reading font-semibold">{p.title}</h3>
                            <p className="text-ui leading-[1.55] text-text-secondary">
                                {p.body}
                            </p>
                        </div>
                    }
                }
            </div>
        </div>
    </section>;
}
