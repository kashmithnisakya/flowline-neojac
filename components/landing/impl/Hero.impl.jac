impl Hero(loggedIn: bool) -> JsxElement {
    return <section
        className="lp-wrap grid items-center gap-10 pt-12 pb-16 sm:pt-16 xl:grid-cols-[minmax(0,5fr)_minmax(0,6fr)] xl:gap-12"
    >
        <div className="flex flex-col gap-6">
            <h1
                className="lp-hero"
            >Your GitHub issues on one line, with an agent for every role.</h1>
            <p className="lp-lead">
                    Seven steps from issue to Done, each owned by a role. Each role has a coding agent that takes the tasks reaching its steps into a sandbox and reports back. You make the calls.
                </p>
            <div className="flex flex-wrap items-center gap-3">
                <PrimaryCta loggedIn={loggedIn} className="w-full sm:w-auto" />
                <Button
                    asChild={True}
                    variant="outline"
                    className="h-10 w-full rounded-xl px-6 text-reading sm:w-auto"
                ><a href="#how">See how it works</a></Button>
            </div>
        </div>
        <div><BoardShot /><PhoneShot /></div>
    </section>;
}
