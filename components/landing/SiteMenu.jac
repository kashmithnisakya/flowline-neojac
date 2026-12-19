"""The public header's links and their disclosure below md: the sections, the docs, the source and Sign in."""

glob:pub DOCS_URL: str = "https://kashmithnisakya.github.io/flowline-neojac/",
         REPO_URL: str = "https://github.com/kashmithnisakya/flowline-neojac",
         SECTIONS: list[list[str]] = [
             ["Flow line", "#draw"],
             ["AI", "#ai"],
             ["GitHub", "#github"],
             ["FAQ", "#faq"],
         ];

glob MENU_LINK: str = "flex min-h-11 items-center rounded-md px-3 text-reading font-medium "
    "text-text-secondary hover:bg-accent hover:text-foreground";

def:pub SiteMenu(loggedIn: bool, onClose: Callable[[], any]) -> JsxElement;
