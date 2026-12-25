"""The sign-in page's right pane: the Software team's seven steps drawn large over the product's two sentences."""

glob NODE: str = "size-[18px] shrink-0 rounded-full border-[3px] border-primary ",
     WIRE: str = "h-[3px] flex-1 bg-primary",
     STEPS: int = 7;

def:pub AuthBand -> JsxElement;
