"""One arrow's label on the flow line: a chip on its wire, and a card saying what the arrow carries and what moves it."""

glob CHIP_LOOK: str = "absolute z-[11] flex items-center justify-center whitespace-nowrap "
         "rounded-md border bg-background text-meta leading-none",
     CHIP_FOCUS: str = " cursor-pointer outline-none hover:border-foreground hover:text-foreground "
         "focus-visible:ring-2 focus-visible:ring-ring",
     BARE_LOOK: str = "absolute z-[11] flex items-center justify-center whitespace-nowrap "
         "rounded-md text-meta leading-none",
     BARE_FOCUS: str = " cursor-pointer outline-none hover:text-foreground focus-visible:ring-2 "
         "focus-visible:ring-ring";

def:pub EdgeChip(
    text: str,
    left: float,
    top: float,
    width: float,
    wire: str = "",
    route: str = "",
    label: str = "",
    carries: str = "",
    moves: str = "",
    lit: bool = False,
    dim: bool = False,
    bare: bool = False,
) -> JsxElement;
