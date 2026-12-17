impl AgentSteps(
    at: str,
    editing: bool,
    draft: dict[str, any],
    roles: list[RoleView],
    steps: list[StepView],
    projects: list[Project],
    repos: list[RepoView],
    models: list[list[str]],
    sandbox: bool,
    handlers: dict[str, any],
) -> JsxElement {
    if at == "Role" {
        return <StepRole
            draft={draft}
            roles={roles}
            editing={editing}
            onPick={handlers["onPickRole"]}
            onField={handlers["onField"]}
            onAll={handlers["onAllRoles"]}
        />;
    }
    if at == "When" {
        return <StepWhen
            draft={draft}
            steps={steps}
            projects={projects}
            onField={handlers["onField"]}
            onToggleStep={handlers["onToggleStep"]}
            onToggleProject={handlers["onToggleProject"]}
        />;
    }
    if at == "Tools" {
        return <StepTools
            draft={draft}
            sandbox={sandbox}
            onToggleDuty={handlers["onToggleDuty"]}
            onAccess={handlers["onAccess"]}
            onToggleTool={handlers["onToggleTool"]}
            onField={handlers["onField"]}
        />;
    }
    if at == "Runs on" {
        return <StepRunsOn
            draft={draft}
            repos={repos}
            models={models}
            onField={handlers["onField"]}
            onGoKeys={handlers["onGoKeys"]}
        />;
    }
    if at == "Prompt" {
        return <StepPrompt draft={draft} onField={handlers["onField"]} />;
    }
    return <StepModel
        draft={draft}
        models={models}
        onField={handlers["onField"]}
        onGoKeys={handlers["onGoKeys"]}
    />;
}
