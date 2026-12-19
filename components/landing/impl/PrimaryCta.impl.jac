impl PrimaryCta(loggedIn: bool, className: str = "") -> JsxElement {
    return <Button
        asChild={True}
        className={"h-10 rounded-xl px-[22px] text-reading font-semibold " + className}
    >
        <a href={"/board" if loggedIn else "/login?mode=signup"}>
            {"Go to your board" if loggedIn else "Create your workspace"}
        </a>
    </Button>;
}
