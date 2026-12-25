"""The app's Toaster: the fixed copy of the registry's sonner component, under a name an install cannot overwrite."""

import from "sonner" { Toaster as SonnerPrimitive }

def:pub Toaster(**props: any) -> JsxElement;
