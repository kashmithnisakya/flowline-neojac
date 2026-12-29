impl tokenText(n: int) -> str {
    if n >= 1000000 {
        return str(Math.round(n / 100000) / 10) + "M";
    }
    if n >= 1000 {
        return str(Math.round(n / 1000)) + "k";
    }
    return str(n);
}

impl AgentsWeek(monday: str) -> JsxElement {
    has rows: list[AgentView] = [];

    async can with entry {
        try {
            read = await (root spawn ListAgents(today=todayIso(), monday=monday));
            got: list[AgentView] = read.reports[0] if read.reports else [];
            rows = [a for a in got if a.for_role and a.week_runs > 0];
        } except Exception as e {
            rows = [];
        }
    }

    if len(rows) == 0 {
        return <span hidden={True} />;
    }
    return <Panel id="agents-week" title="Agents this week" flush={True}>
        <table className="data-table w-full" data-agents-week="">
            <thead>
                <tr>
                    <th>Agent</th>
                    <th className="text-right">Runs</th>
                    <th className="text-right">Done</th>
                    <th className="text-right">Cancelled</th>
                    <th className="text-right">Tokens</th>
                </tr>
            </thead>
            <tbody>
                {
                    for a in rows {
                        <tr key={a.id}>
                            <td>{a.name}</td>
                            <td className="num text-right">{str(a.week_runs)}</td>
                            <td className="num text-right">{str(a.week_done)}</td>
                            <td className="num text-right">{str(a.week_cancelled)}</td>
                            <td className="num text-right">
                                {tokenText(a.week_tokens)}
                            </td>
                        </tr>
                    }
                }
            </tbody>
        </table>
    </Panel>;
}
