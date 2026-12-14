"""The root layout: the app's chrome around a signed-in page, and the guard that sends anyone else to sign in."""

import from "@jac/runtime" { Navigate, Outlet, navigate, useLocation }
import from "react" { useEffect, useLayoutEffect }

glob PUBLIC_PATHS: list[str] = ["/", "/login"];

def:pub layout -> JsxLayout;
