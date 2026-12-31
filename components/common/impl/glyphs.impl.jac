impl Spinner(className: str = "") -> JsxElement {
    return <svg
        className={"animate-spin" + (" " + className if className else "")}
        width={14}
        height={14}
        viewBox="0 0 24 24"
        fill="none"
        stroke="currentColor"
        strokeWidth={2}
        strokeLinecap="round"
        aria-hidden="true"
    ><path d="M21 12a9 9 0 1 1-6.219-8.56" /></svg>;
}

impl WarnIcon(size: int = 14, className: str = "") -> JsxElement {
    return <svg
        className={className}
        width={size}
        height={size}
        viewBox="0 0 24 24"
        fill="none"
        stroke="currentColor"
        strokeWidth={2}
        strokeLinecap="round"
        strokeLinejoin="round"
        aria-hidden="true"
    >
        <path
            d="m21.73 18-8-14a2 2 0 0 0-3.48 0l-8 14A2 2 0 0 0 4 20h16a2 2 0 0 0 1.73-2Z"
        />
        <path d="M12 9v4" />
        <path d="M12 17h.01" />
    </svg>;
}

impl OfflineIcon(size: int = 14, className: str = "") -> JsxElement {
    return <svg
        className={className}
        width={size}
        height={size}
        viewBox="0 0 24 24"
        fill="none"
        stroke="currentColor"
        strokeWidth={2}
        strokeLinecap="round"
        strokeLinejoin="round"
        aria-hidden="true"
    >
        <path d="M12 20h.01" />
        <path d="M8.5 16.429a5 5 0 0 1 7 0" />
        <path d="M5 12.859a10 10 0 0 1 5.17-2.69" />
        <path d="M19 12.859a10 10 0 0 0-2.007-1.523" />
        <path d="M2 8.82a15 15 0 0 1 4.177-2.643" />
        <path d="M22 8.82a15 15 0 0 0-11.288-3.764" />
        <path d="m2 2 20 20" />
    </svg>;
}

impl ClockIcon(size: int = 12, className: str = "") -> JsxElement {
    return <svg
        className={"shrink-0 " + className}
        width={size}
        height={size}
        viewBox="0 0 12 12"
        fill="none"
        stroke="currentColor"
        strokeWidth={1.4}
        strokeLinecap="round"
        strokeLinejoin="round"
        aria-hidden="true"
    ><circle cx={6} cy={6} r={4.6} /><path d="M6 3.4V6l1.8 1.2" /></svg>;
}

impl LockIcon(size: int = 14, className: str = "") -> JsxElement {
    return <svg
        className={"shrink-0 " + className}
        width={size}
        height={size}
        viewBox="0 0 16 16"
        fill="none"
        stroke="currentColor"
        strokeWidth={1.5}
        strokeLinecap="round"
        strokeLinejoin="round"
        aria-hidden="true"
    >
        <rect x={3.25} y={7.25} width={9.5} height={6.5} rx={1.5} />
        <path d="M5.5 7.25V5a2.5 2.5 0 0 1 5 0v2.25" />
    </svg>;
}
