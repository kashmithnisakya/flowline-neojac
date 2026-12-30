"""Setup's Tests step: the command the role that changes code may run to test its
change."""

def:pub TestsStep(onDone: Callable[[], any], onBack: Callable[[], any]) -> JsxElement;
