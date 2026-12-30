"""The workspace menu's help: the docs, the keyboard sheet and what changed in this
release."""

def:pub showKeys;

def:pub HelpItems(mod: str, onKeys: Callable[[], any]) -> JsxElement;
