impl AuthBand -> JsxElement {
    return <aside
        className="dark hidden min-w-0 flex-1 flex-col justify-center gap-8 border-l bg-bg-sidebar p-12 text-foreground lg:flex"
    >
        <div aria-hidden="true" data-auth-line="true" className="flex items-center">
            {
                for i in range(STEPS) {
                    <span key={str(i)} className="contents">
                        {
                            if i > 0 {
                                <span key="w" className={WIRE} />
                            }
                        }
                        <span
                            className={NODE + ("bg-primary" if i == STEPS - 1 else "")}
                        />
                    </span>
                }
            }
        </div>
        <p
            className="text-[clamp(34px,3.2vw,46px)] leading-[1.04] font-bold tracking-[-0.03em] text-balance"
        >
                Seven steps from issue to Done.
                <br /><span className="text-text-tertiary">The board follows.</span></p>
    </aside>;
}
