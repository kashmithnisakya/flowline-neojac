"""The sidebar's projects with their open counts; picking one scopes every page to it."""

import from "@jac/runtime" { navigate }
import from "react" { useEffect }

glob SCOPED: list[str] = ["/board", "/flowlines", "/roadmap"];

def:pub SidebarProjects(path: str) -> JsxElement;
