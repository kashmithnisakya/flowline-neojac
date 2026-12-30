impl RepoSwitches(repo: RepoView, onChanged: Callable[[], any]) -> JsxElement {
    held: dict[str, bool] = {
        "auto_sync": repo.auto_sync,
        "auto_done": repo.auto_done,
        "auto_close": repo.auto_close,
        "label_sync": repo.label_sync,
        "auto_issue": repo.auto_issue,
    };

    async def flip(key: str, on: bool) {
        await flipRepo(key, repo.id, on);
        await onChanged();
    }

    return <div className="flex flex-col gap-6" data-repo-switches={repo.full_name}>
        <SettingsGroup title="From GitHub" group="from-github" detail={repo.full_name}>
            {
                for row in FROM_GITHUB {
                    <AutomationRow
                        key={row[0]}
                        id={row[0] + "-" + repo.id}
                        first={row[0] in ["auto_sync", "auto_close"]}
                        title={row[1]}
                        detail={row[2]}
                        checked={held[row[0]]}
                        onChange={lambda (v: bool) { launch(flip(row[0], v)); }}
                    />
                }
            }
        </SettingsGroup>
        <SettingsGroup title="To GitHub" group="to-github" detail={repo.full_name}>
            {
                for row in TO_GITHUB {
                    <AutomationRow
                        key={row[0]}
                        id={row[0] + "-" + repo.id}
                        first={row[0] in ["auto_sync", "auto_close"]}
                        title={row[1]}
                        detail={row[2]}
                        checked={held[row[0]]}
                        onChange={lambda (v: bool) { launch(flip(row[0], v)); }}
                    />
                }
            }
        </SettingsGroup>
    </div>;
}
