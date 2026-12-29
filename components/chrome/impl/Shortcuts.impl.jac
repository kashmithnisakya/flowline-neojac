impl Shortcuts(
    onPalette: Callable[[], any],
    onChat: Callable[[], any],
    onKeys: Callable[[bool], any],
    onSettings: Callable[[], any],
) -> JsxElement {
    useEffect(
        lambda -> any {
            onKey = lambda (e: any) {
                live = jacIsLoggedIn()
                    and str(window.location.pathname) not in QUIET_PATHS;
                if live and (e.metaKey or e.ctrlKey) {
                    key = str(e.key).lower();
                    if key == "k" {
                        e.preventDefault();
                        launch(onPalette());
                    } elif key == "/" or e.code == "Slash" {
                        e.preventDefault();
                        launch(onChat());
                    } elif key == "," or e.code == "Comma" {
                        e.preventDefault();
                        launch(onSettings());
                    }
                } elif live
                    and e.key == "?"
                    and not e.altKey
                    and not e.defaultPrevented
                    and not typingIn(e.target)
                    and not document.querySelector("[role=menu], [role=listbox]")
                {
                    e.preventDefault();
                    launch(onKeys(False));
                }
            };
            onAsked = lambda (e: any) { launch(onKeys(True)); };
            window.addEventListener("keydown", onKey);
            window.addEventListener(KEYS_EVENT, onAsked);
            return lambda {
                window.removeEventListener("keydown", onKey);
                window.removeEventListener(KEYS_EVENT, onAsked);
            };
        },
        [],
    );
    return <></>;
}
