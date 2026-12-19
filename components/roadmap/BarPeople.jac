"""The people on a roadmap bar: as many faces as the bar has room for, then how many more there are."""

glob FROM: list[str] = ["flex", "hidden @[50px]:flex", "hidden @[76px]:flex"],
     ONLY: list[str] = ["flex @[50px]:hidden", "hidden @[50px]:flex @[76px]:hidden"];

def:pub BarPeople(names: list[str]) -> JsxElement;
