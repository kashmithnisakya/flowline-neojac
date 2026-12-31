impl SetupCard(at: str, steps: list[StepView], body: JsxElement) -> JsxElement {
    return <div
        data-setup-card="true"
        data-setup-at={at}
        className="surface grid grid-cols-1 overflow-hidden rounded-xl md:grid-cols-[minmax(0,1fr)_minmax(0,24rem)]"
    >
        <div className="flex min-w-0 flex-col gap-6 p-4 sm:p-8">
            <SetupStepper at={at} />
            {body}
        </div>
        <SetupSteps steps={steps} />
    </div>;
}
