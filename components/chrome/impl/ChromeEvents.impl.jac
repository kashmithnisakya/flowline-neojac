impl ChromeEvents(
    onRenamed: Callable[[str], any],
    onTheme: Callable[[], any],
    onChat: Callable[[], any],
    onFlip: Callable[[], any],
    onWide: Callable[[bool], any],
    onNarrow: Callable[[bool], any],
    onSettings: Callable[[str, str], any],
) -> JsxElement {
    useEffect(
        lambda -> any {
            w: any = window;
            renamed = lambda (e: any) {
                name = str(e.detail.name or "") if e.detail else "";
                if name {
                    launch(onRenamed(name));
                }
            };
            theme = lambda (e: any) { onTheme() };
            chat = lambda (e: any) { onChat() };
            flip = lambda (e: any) { onFlip() };
            settings = lambda (e: any) {
                detail: dict[str, any] = e.detail or {};
                section = str(detail["section"] or "") if "section" in detail else "";
                ask = str(detail["ask"] or "") if "ask" in detail else "";
                launch(onSettings(section, ask));
            };
            wideQ: any = w.matchMedia("(min-width: 1280px)");
            mdQ: any = w.matchMedia("(min-width: 768px)");
            wideNow = lambda (e: any) { onWide(bool(e.matches)) };
            mdNow = lambda (e: any) { onNarrow(not bool(e.matches)) };
            launch(onWide(bool(wideQ.matches)));
            launch(onNarrow(not bool(mdQ.matches)));
            w.addEventListener("flowline:org-renamed", renamed);
            w.addEventListener("flowline:theme", theme);
            w.addEventListener(CHAT_EVENT, chat);
            w.addEventListener(CHAT_FLIP_EVENT, flip);
            w.addEventListener(SETTINGS_EVENT, settings);
            wideQ.addEventListener("change", wideNow);
            mdQ.addEventListener("change", mdNow);
            return lambda {
                w.removeEventListener("flowline:org-renamed", renamed);
                w.removeEventListener("flowline:theme", theme);
                w.removeEventListener(CHAT_EVENT, chat);
                w.removeEventListener(CHAT_FLIP_EVENT, flip);
                w.removeEventListener(SETTINGS_EVENT, settings);
                wideQ.removeEventListener("change", wideNow);
                mdQ.removeEventListener("change", mdNow);
            };
        },
        [],
    );
    return <></>;
}
