"""A settings row: a label and a line of help on the left, the control on the right."""

def:pub SettingRow(
    label: str, hint: str = "", htmlFor: str = "", children: any = None
) -> JsxElement;
