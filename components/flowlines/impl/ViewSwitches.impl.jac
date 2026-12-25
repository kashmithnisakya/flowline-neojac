impl ViewSwitches(
    narrow: bool = False,
    showList: bool = False,
    phoneView: str = "list",
    lineView: str = "flow",
    onPhoneView: Callable[[str], any] = None,
    onView: Callable[[str], any] = None,
) -> JsxElement {
    return <>
        {
            if narrow {
                <Segmented
                    key="phoneview"
                    label="Show"
                    options={PHONE_VIEWS}
                    value={phoneView}
                    onChange={onPhoneView}
                />
            }
        }
        {
            if not showList {
                <Segmented
                    key="layout"
                    label="Layout"
                    options={LAYOUTS}
                    value={lineView}
                    onChange={onView}
                />
            }
        }
    </>;
}
