impl ChatKeyNote(onKey: Callable[[], any]) -> JsxElement {
    maker = str(makerOf(CHAT_AGENT)["name"]);
    return <div
        data-chat-key-note="true"
        className="surface grid justify-items-start gap-3 border-warning/60 px-4 py-3"
    >
        <p className="text-ui text-pretty">
            {"The chat runs on "
                + codingAgent(CHAT_AGENT)
                + ", whichever agent your roles use, so it needs an "
                + maker
                + " key."}
        </p>
        <Button
            variant="outline"
            className="max-lg:min-h-11"
            onClick={lambda { onKey() }}
        >{"Add an " + maker + " key"}</Button>
    </div>;
}
