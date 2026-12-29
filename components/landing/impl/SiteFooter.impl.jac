impl SiteFooter -> JsxElement {
    return <footer className="border-t">
        <div className="lp-wrap flex flex-wrap items-center gap-x-6 gap-y-3 pt-6 pb-8">
            <span className="flex items-center gap-2">
                <RouteMark size={22} />
                <span className="text-meta text-text-tertiary">
                        MIT licensed. Built with Jac.
                    </span>
            </span>
            <nav
                aria-label="Footer"
                className="flex flex-wrap gap-x-6 gap-y-1 text-ui text-text-secondary sm:ml-auto"
            >
                <a
                    href={DOCS_URL}
                    target="_blank"
                    rel="noopener noreferrer"
                    className={FOOT_LINK}
                >
                        Docs
                    </a>
                <a
                    href={REPO_URL}
                    target="_blank"
                    rel="noopener noreferrer"
                    className={FOOT_LINK}
                >
                        GitHub
                    </a>
                <a href="#faq" className={FOOT_LINK}>FAQ</a>
                <a
                    href={REPO_URL + "/blob/HEAD/LICENSE"}
                    target="_blank"
                    rel="noopener noreferrer"
                    className={FOOT_LINK}
                >
                        License
                    </a>
                <a
                    href={REPO_URL + "/issues"}
                    target="_blank"
                    rel="noopener noreferrer"
                    className={FOOT_LINK}
                >
                        Contact
                    </a>
            </nav>
        </div>
    </footer>;
}
