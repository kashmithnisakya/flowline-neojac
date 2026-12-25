"""The roadmap's sticky task column, narrow on a phone so the weeks still show."""

glob:pub LABEL_OFFSET: str = "left-(--label)";

def:pub LabelCell(className: str = "", children: any = None) -> JsxElement;
