"""Setup's GitHub step: connect the App, pick the first project's repository, and bring
its open issues in."""

def:pub GithubStep(
    projectId: str,
    projectName: str,
    onNext: Callable[[], any],
    onBack: Callable[[], any],
) -> JsxElement;
