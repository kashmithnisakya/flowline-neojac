"""The 150ms cross-fade from a page's first-load frame to its content, so no frame in
between is blank."""

import from "react" { useEffect }

def:pub Reveal(
    ready: bool, frame: any, className: str = "", children: any = None
) -> JsxElement;
