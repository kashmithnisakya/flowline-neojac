"""The app's toaster, placed clear of the docked Ask column, the phone tab bar and the Ask sheet."""

glob TAB_CLEAR: str = "calc(4.5rem + env(safe-area-inset-bottom))",
     OPTIONS: dict[str, any] = {
         "classNames": {
             "toast": "rounded-xl! border-border! font-sans! text-[13.5px]! shadow-xl!",
             "title": "font-medium!",
             "description": "text-muted-foreground!",
             "error": "border-l-2! border-l-destructive!",
         },
     };

def:pub Toasts(narrow: bool, askSheet: bool, docked: bool, tabBar: bool) -> JsxElement;
