"""The app's toaster, placed clear of the docked chat column, the phone tab bar and the chat sheet."""

glob TAB_CLEAR: str = "calc(4.5rem + env(safe-area-inset-bottom))",
     OPTIONS: dict[str, any] = {
         "classNames": {
             "toast": "rounded-xl! border-border! font-sans! text-ui! shadow-xl!",
             "title": "font-medium!",
             "description": "text-muted-foreground!",
             "error": "border-l-2! border-l-destructive!",
         },
     };

def:pub Toasts(narrow: bool, sheet: bool, docked: bool, tabBar: bool) -> JsxElement;
