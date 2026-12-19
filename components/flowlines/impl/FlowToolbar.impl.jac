impl FlowToolbar(
    narrow: bool = False,
    showList: bool = False,
    phoneView: str = "list",
    lineView: str = "flow",
    zoom: float = 1.0,
    pending: bool = False,
    onPhoneView: Callable[[str], any] = None,
    onView: Callable[[str], any] = None,
    onZoom: Callable[[int], any] = None,
    onActual: Callable[[], any] = None,
    onFit: Callable[[], any] = None,
) -> JsxElement {
    return <div className={"toolbar min-w-0" + (" pointer-events-none" if pending else "")}>
        <span
            data-set-by="flowline"
            title={SET_NOTE}
            className="inline-flex h-7 shrink-0 items-center rounded-md border px-2 text-meta text-text-secondary"
        >
            Set by Flowline
        </span>
        <ViewSwitches
            narrow={narrow}
            showList={showList}
            phoneView={phoneView}
            lineView={lineView}
            onPhoneView={onPhoneView}
            onView={onView}
        />
        <span className="meta hidden min-w-0 md:inline">{HINT_VIEW}</span>
        {
            if not showList {
                <div key="zoom" className="ml-auto flex items-center">
                    <ZoomControls
                        zoom={zoom}
                        pending={pending}
                        onOut={lambda {
                            if onZoom {
                                launch(onZoom(-1));
                            }
                        }}
                        onIn={lambda {
                            if onZoom {
                                launch(onZoom(1));
                            }
                        }}
                        onActual={onActual}
                        onFit={onFit}
                    />
                </div>
            }
        }
    </div>;
}
