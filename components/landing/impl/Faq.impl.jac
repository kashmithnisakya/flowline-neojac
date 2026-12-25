impl Faq -> JsxElement {
    return <section id="faq" className="border-t">
        <div className="lp-wrap flex flex-col gap-4 py-16">
            <h2 className="text-page font-semibold">Questions</h2>
            <div className="border-t">
                {
                    for f in FAQS {
                        <details key={f.q} className="group border-b">
                            <summary
                                className="flex min-h-12 cursor-pointer list-none items-center justify-between gap-6 py-3 text-reading font-medium [&::-webkit-details-marker]:hidden"
                            >
                                {f.q}
                                <svg
                                    width={16}
                                    height={16}
                                    viewBox="0 0 16 16"
                                    aria-hidden="true"
                                    className="shrink-0 text-text-tertiary transition-transform duration-150 group-open:rotate-45"
                                >
                                    <path
                                        d="M8 3v10M3 8h10"
                                        fill="none"
                                        stroke="currentColor"
                                        strokeWidth={1.6}
                                        strokeLinecap="round"
                                    />
                                </svg>
                            </summary>
                            <p
                                className="max-w-[68ch] pb-4 text-ui leading-[1.55] text-text-secondary"
                            >{f.a}</p>
                        </details>
                    }
                }
            </div>
        </div>
    </section>;
}
